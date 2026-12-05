#![deny(unsafe_code)]

//! Shared command-line glue for Symaira Rust tools.
//!
//! Every tool exposes the same global pair of flags for machine-readable
//! output and the same `version --json` handshake, but the resolution rules
//! and error mapping drifted between hand-written implementations. This crate
//! owns the behavior (never the help text, never printing) so consumers can
//! keep their own `about`/`long_about` and still behave identically:
//!
//! * [`OutputFormat`] is the closed set of formats: `text`, `json`, `yaml`.
//! * [`resolve`] is the single resolver that turns `--output` and `--json`
//!   into one [`OutputFormat`] or an [`OutputFlagError`].
//! * `GlobalOutputArgs` (feature `clap`) supplies the `#[command(flatten)]`
//!   flags for a consumer's root command.
//! * [`version`] renders the [`symaira_core_version::Info`] payload for
//!   `version --json` and the plain `tool vX.Y.Z` line.
//!
//! # Output format resolution
//!
//! `--json` is a shorthand for `--output json`, and it wins over an explicit
//! `--output` when both select JSON:
//!
//! | `--output` | `--json` | Resolved | Reason |
//! |---|---|---|---|
//! | absent | absent | [`OutputFormat::Text`] | Historical default |
//! | `text`/`json`/`yaml` | absent | that format | Explicit selection |
//! | absent | present | [`OutputFormat::Json`] | Shorthand |
//! | `json` | present | [`OutputFormat::Json`] | Both agree |
//! | `text` or `yaml` | present | [`OutputFlagError`] | Conflicting request |
//! | invalid value | any | [`OutputFlagError`] | Unknown format |
//!
//! Both errors are usage errors: [`OutputFlagError::to_cli_error`] maps them
//! to [`symaira_core_exit::ExitCode::NoInput`] (2), the same status the
//! ecosystem uses for malformed command lines.
//!
//! # Example
//!
//! ```
//! use symaira_core_cli::{OutputFormat, resolve};
//!
//! assert_eq!(resolve(None, false).unwrap(), OutputFormat::Text);
//! assert_eq!(resolve(None, true).unwrap(), OutputFormat::Json);
//! assert_eq!(resolve(Some("YAML"), false).unwrap(), OutputFormat::Yaml);
//! assert_eq!(resolve(Some("json"), true).unwrap(), OutputFormat::Json);
//! assert!(resolve(Some("text"), true).is_err());
//! assert!(resolve(Some("xml"), false).is_err());
//! ```

use std::fmt;
use std::str::FromStr;

use symaira_core_exit::{CliError, ErrorKind, ExitCode};

pub use symaira_core_version::{Info, WriteError, new as new_info};

/// Machine-readable output format selected by the global `--output` flag.
///
/// Names are matched ASCII case-insensitively and are rendered in lowercase by
/// [`fmt::Display`]; no surrounding whitespace is accepted.
#[derive(Clone, Copy, Debug, Default, Eq, Hash, PartialEq)]
pub enum OutputFormat {
    /// Human-readable plain text. This is the default.
    #[default]
    Text,
    /// Machine-readable JSON document.
    Json,
    /// Machine-readable YAML document.
    Yaml,
}

impl OutputFormat {
    /// Stable lowercase flag value for this format.
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Text => "text",
            Self::Json => "json",
            Self::Yaml => "yaml",
        }
    }
}

impl fmt::Display for OutputFormat {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(self.as_str())
    }
}

impl FromStr for OutputFormat {
    type Err = OutputFlagError;

    fn from_str(value: &str) -> Result<Self, Self::Err> {
        if value.eq_ignore_ascii_case("text") {
            Ok(Self::Text)
        } else if value.eq_ignore_ascii_case("json") {
            Ok(Self::Json)
        } else if value.eq_ignore_ascii_case("yaml") {
            Ok(Self::Yaml)
        } else {
            Err(OutputFlagError::UnknownFormat {
                value: value.to_owned(),
            })
        }
    }
}

/// Usage error raised by the global output flags.
///
/// Every variant is a command-line error, not a runtime failure, so it maps to
/// exit status 2 through [`Self::to_cli_error`].
#[derive(Clone, Debug, Eq, PartialEq)]
pub enum OutputFlagError {
    /// `--output` carried a value outside `text`, `json` and `yaml`.
    UnknownFormat {
        /// The rejected value, as supplied on the command line.
        value: String,
    },
    /// `--json` was combined with an explicit `--output text` or `--output yaml`.
    ConflictingOutput {
        /// The conflicting `--output` value.
        output: OutputFormat,
    },
}

impl OutputFlagError {
    /// Exit status this usage error maps to (2, [`ExitCode::NoInput`]).
    pub const fn exit_code(&self) -> ExitCode {
        ExitCode::NoInput
    }

    /// Render this usage error as a typed CLI error for the consumer to report.
    pub fn to_cli_error(&self) -> CliError {
        CliError::new(self.exit_code(), ErrorKind::Validation, self.to_string())
    }
}

impl fmt::Display for OutputFlagError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::UnknownFormat { value } => write!(
                f,
                "invalid value {value:?} for --output: expected text, json or yaml"
            ),
            Self::ConflictingOutput { output } => write!(
                f,
                "--json conflicts with --output {output}: pass --json or --output <format>, not both"
            ),
        }
    }
}

impl std::error::Error for OutputFlagError {}

impl From<OutputFlagError> for CliError {
    fn from(error: OutputFlagError) -> Self {
        error.to_cli_error()
    }
}

/// Resolve the global output flags into exactly one [`OutputFormat`].
///
/// `output` is the raw `--output` value (already parsed only for its presence);
/// `json` is whether the `--json` shorthand was supplied. Precedence is
/// documented at the crate level: the shorthand selects JSON, a conflicting
/// explicit format is a usage error.
///
/// # Errors
///
/// Returns [`OutputFlagError::UnknownFormat`] for a value outside
/// `text`/`json`/`yaml` and [`OutputFlagError::ConflictingOutput`] when
/// `--json` is combined with `--output text` or `--output yaml`.
#[must_use = "the resolved output format must be used or the usage error handled"]
pub fn resolve(output: Option<&str>, json: bool) -> Result<OutputFormat, OutputFlagError> {
    let selected = output.map(str::parse::<OutputFormat>).transpose()?;
    match (json, selected) {
        (false, None) => Ok(OutputFormat::Text),
        (false, Some(format)) => Ok(format),
        (true, None | Some(OutputFormat::Json)) => Ok(OutputFormat::Json),
        (true, Some(format)) => Err(OutputFlagError::ConflictingOutput { output: format }),
    }
}

/// Root-command flags for the global output contract.
///
/// Flatten this into the consumer's root command so `--output` and `--json`
/// are accepted before and after subcommands. The struct intentionally carries
/// no help text: consumers keep ownership of their own `about`/`long_about` and
/// can attach their wording with `#[command(flatten)]` overrides if needed.
///
/// ```
/// # #[cfg(feature = "clap")] {
/// use clap::Parser;
/// use symaira_core_cli::{GlobalOutputArgs, OutputFormat};
///
/// #[derive(Debug, Parser)]
/// struct Cli {
///     #[command(subcommand)]
///     command: Option<Command>,
///     #[command(flatten)]
///     output: GlobalOutputArgs,
/// }
///
/// #[derive(Debug, clap::Subcommand)]
/// enum Command {
///     Version,
/// }
///
/// let cli = Cli::try_parse_from(["tool", "version", "--json"]).unwrap();
/// assert_eq!(cli.output.resolve().unwrap(), OutputFormat::Json);
/// # }
/// ```
#[cfg(feature = "clap")]
#[derive(Clone, Debug, Default, Eq, PartialEq, clap::Args)]
pub struct GlobalOutputArgs {
    // `--output FORMAT`; the value is parsed by `resolve`, so an invalid value
    // is reported by this crate's resolver instead of clap's error path.
    #[arg(long, global = true, value_name = "FORMAT")]
    pub output: Option<String>,

    // `--json` shorthand for `--output json`.
    #[arg(long, global = true)]
    pub json: bool,
}

#[cfg(feature = "clap")]
impl GlobalOutputArgs {
    /// Resolve the parsed flags into one [`OutputFormat`].
    ///
    /// # Errors
    ///
    /// Returns the same usage errors as [`resolve`].
    pub fn resolve(&self) -> Result<OutputFormat, OutputFlagError> {
        resolve(self.output.as_deref(), self.json)
    }
}

/// Plain-text and JSON renderings of the `version` handshake payload.
///
/// These render strings only; writing them to stdout (and the trailing
/// newline) stays with the consumer. Field names come from
/// [`symaira_core_version::Info`] and are never restated here.
pub mod version {
    use symaira_core_version::Info;

    /// Render the plain `tool vX.Y.Z` line.
    ///
    /// The leading `v` is added here, so a `version` that already starts with
    /// `v` is not doubled.
    pub fn text(info: &Info) -> String {
        let version = info.version.strip_prefix('v').unwrap_or(&info.version);
        format!("{} v{version}", info.tool)
    }

    /// Render the compact JSON handshake document.
    ///
    /// The result carries no trailing newline; callers write it followed by
    /// exactly one newline, matching [`Info::write`]. Byte-for-byte output is
    /// [`Info::json`] (same field order and escaping) decoded as UTF-8, which
    /// always succeeds because `serde_json` emits UTF-8 only.
    ///
    /// # Errors
    ///
    /// Returns the serialization error from [`Info::json`].
    pub fn json(info: &Info) -> Result<String, serde_json::Error> {
        let bytes = info.json()?;
        Ok(String::from_utf8_lossy(&bytes).into_owned())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn resolve_follows_documented_precedence() {
        let cases: &[(Option<&str>, bool, Result<OutputFormat, OutputFlagError>)] = &[
            (None, false, Ok(OutputFormat::Text)),
            (None, true, Ok(OutputFormat::Json)),
            (Some("text"), false, Ok(OutputFormat::Text)),
            (Some("json"), false, Ok(OutputFormat::Json)),
            (Some("yaml"), false, Ok(OutputFormat::Yaml)),
            (Some("JSON"), false, Ok(OutputFormat::Json)),
            (Some("Yaml"), false, Ok(OutputFormat::Yaml)),
            (Some("json"), true, Ok(OutputFormat::Json)),
            (
                Some("text"),
                true,
                Err(OutputFlagError::ConflictingOutput {
                    output: OutputFormat::Text,
                }),
            ),
            (
                Some("yaml"),
                true,
                Err(OutputFlagError::ConflictingOutput {
                    output: OutputFormat::Yaml,
                }),
            ),
            (
                Some("xml"),
                false,
                Err(OutputFlagError::UnknownFormat {
                    value: "xml".to_owned(),
                }),
            ),
            (
                Some(""),
                false,
                Err(OutputFlagError::UnknownFormat {
                    value: String::new(),
                }),
            ),
            (
                Some(" json"),
                false,
                Err(OutputFlagError::UnknownFormat {
                    value: " json".to_owned(),
                }),
            ),
            (
                Some("yaml"),
                true,
                Err(OutputFlagError::ConflictingOutput {
                    output: OutputFormat::Yaml,
                }),
            ),
        ];

        for (output, json, expected) in cases {
            let actual = resolve(*output, *json);
            assert_eq!(
                actual, *expected,
                "resolve({output:?}, {json}) produced {actual:?}"
            );
        }
    }

    #[test]
    fn format_round_trips_through_display_and_parse() {
        for format in [OutputFormat::Text, OutputFormat::Json, OutputFormat::Yaml] {
            assert_eq!(format.to_string(), format.as_str());
            assert_eq!(format.as_str().parse::<OutputFormat>().unwrap(), format);
            assert_eq!(
                format
                    .as_str()
                    .to_uppercase()
                    .parse::<OutputFormat>()
                    .unwrap(),
                format
            );
        }
    }

    #[test]
    fn output_flag_errors_are_usage_errors_with_exit_code_two() {
        let errors = [
            OutputFlagError::UnknownFormat {
                value: "csv".to_owned(),
            },
            OutputFlagError::ConflictingOutput {
                output: OutputFormat::Text,
            },
        ];

        for error in errors {
            assert_eq!(error.exit_code(), ExitCode::NoInput);
            assert_eq!(error.exit_code().as_u8(), 2);

            let cli = error.to_cli_error();
            assert_eq!(cli.code, ExitCode::NoInput);
            assert_eq!(cli.kind, ErrorKind::Validation);
            assert_eq!(cli.to_string(), error.to_string());

            let converted: CliError = error.clone().into();
            assert_eq!(converted.code, ExitCode::NoInput);
            assert_eq!(converted.kind, ErrorKind::Validation);
        }
    }

    #[test]
    fn output_flag_error_messages_name_the_offending_input() {
        assert_eq!(
            OutputFlagError::UnknownFormat {
                value: "csv".to_owned()
            }
            .to_string(),
            "invalid value \"csv\" for --output: expected text, json or yaml"
        );
        assert_eq!(
            OutputFlagError::ConflictingOutput {
                output: OutputFormat::Yaml
            }
            .to_string(),
            "--json conflicts with --output yaml: pass --json or --output <format>, not both"
        );
    }

    #[test]
    fn version_text_renders_plain_line() {
        let cases = [
            ("symvault", "1.4.0", "symvault v1.4.0"),
            ("symseeker", "0.0.0", "symseeker v0.0.0"),
            ("symdesk", "v2.1.3", "symdesk v2.1.3"),
        ];

        for (tool, release, expected) in cases {
            let info = new_info(tool, release, 1);
            assert_eq!(version::text(&info), expected);
        }
    }

    #[test]
    fn version_json_matches_info_payload_without_trailing_newline() {
        let info = new_info("symvault", "1.4.0", 2);
        let rendered = version::json(&info).unwrap();

        assert_eq!(
            rendered,
            r#"{"tool":"symvault","version":"1.4.0","schema_version":2}"#
        );
        assert!(!rendered.ends_with('\n'));
        assert_eq!(rendered.as_bytes(), info.json().unwrap().as_slice());

        let decoded: Info = serde_json::from_str(&rendered).unwrap();
        assert_eq!(decoded, info);
    }
}

#[cfg(all(test, feature = "clap"))]
mod clap_tests {
    use clap::Parser;

    use super::*;

    #[derive(Debug, Parser)]
    struct TestCli {
        #[command(subcommand)]
        command: Option<TestCommand>,
        #[command(flatten)]
        output: GlobalOutputArgs,
    }

    #[derive(Debug, clap::Subcommand)]
    enum TestCommand {
        Version,
    }

    fn parse(argv: &[&str]) -> TestCli {
        TestCli::try_parse_from(argv).expect("argv should parse")
    }

    #[test]
    fn flattened_flags_resolve_before_and_after_subcommands() {
        let cases: &[(&[&str], Result<OutputFormat, OutputFlagError>)] = &[
            (&["tool"], Ok(OutputFormat::Text)),
            (&["tool", "--json"], Ok(OutputFormat::Json)),
            (&["tool", "--output", "yaml"], Ok(OutputFormat::Yaml)),
            (&["tool", "--output=json"], Ok(OutputFormat::Json)),
            (
                &["tool", "--json", "--output", "json"],
                Ok(OutputFormat::Json),
            ),
            (&["tool", "version", "--json"], Ok(OutputFormat::Json)),
            (
                &["tool", "version", "--output", "yaml"],
                Ok(OutputFormat::Yaml),
            ),
            (
                &["tool", "version", "--json", "--output", "text"],
                Err(OutputFlagError::ConflictingOutput {
                    output: OutputFormat::Text,
                }),
            ),
            (
                &["tool", "version", "--output", "csv"],
                Err(OutputFlagError::UnknownFormat {
                    value: "csv".to_owned(),
                }),
            ),
        ];

        for (argv, expected) in cases {
            let cli = parse(argv);
            assert_eq!(cli.output.resolve(), *expected, "argv {argv:?}");
        }
    }

    #[test]
    fn global_flags_after_a_subcommand_are_visible_on_the_root() {
        let cli = parse(&["tool", "version", "--json"]);
        assert!(matches!(cli.command, Some(TestCommand::Version)));
        assert!(cli.output.json);
        assert_eq!(cli.output.output, None);

        let cli = parse(&["tool", "--output", "yaml", "version"]);
        assert!(matches!(cli.command, Some(TestCommand::Version)));
        assert!(!cli.output.json);
        assert_eq!(cli.output.output.as_deref(), Some("yaml"));
    }

    #[test]
    fn shared_flags_carry_no_help_text() {
        use clap::CommandFactory;

        let command = TestCli::command();
        for id in ["output", "json"] {
            let argument = command
                .get_arguments()
                .find(|argument| argument.get_id() == id)
                .unwrap_or_else(|| panic!("missing flattened argument {id}"));
            assert!(argument.get_help().is_none(), "{id} owns short help");
            assert!(argument.get_long_help().is_none(), "{id} owns long help");
        }
    }
}
