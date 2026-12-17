# Course Calculator block for Moodle

`block_course_calculator` is a Moodle block plugin that provides a calculator directly in the block region. It is useful on course pages and activity pages where learners need a calculator without leaving the current Moodle page.

## Features

- Per-block mode selection: `Basic` or `Scientific`
- Keyboard and mouse input
- Windows Calculator inspired behaviour in `Basic` mode
- Scientific functions such as powers, square root, factorial, trigonometry, logarithms and constants
- Five-row calculation history
- Memory actions: `MC`, `MR`, `M+`, `M-`
- Readable grouped number display for large values
- Copying the full display removes visual grouping from valid numbers and Scientific expressions
- Dot decimal output for Moodle quiz answer compatibility

## Requirements

Course Calculator v2.0.0 (build `2026121701`) supports Moodle 5.0, 5.1, 5.2 and 5.3. Sites on Moodle 4.x must upgrade Moodle before installing v2.0.0. The published v1.0.8 release remains available for compatible older sites.

## Installation

Install the plugin using Moodle's standard plugin installation process:

1. Log in as an administrator.
2. Go to `Site administration > Plugins > Install plugins`.
3. Upload the plugin zip package.
4. Follow Moodle's installation and upgrade steps.

After installation, turn editing on and add the `Course Calculator` block to the required course or activity page.

## Configuration

Each block instance can be configured separately.

- Calculator mode: `Basic` or `Scientific`

This allows one page to use a simple calculator while another uses the scientific layout.

Both modes accept dot or comma decimal input from the keyboard and pasted text. Completed results always use a decimal point in the display and when copied in full, for example `1.1428571429`. The clipboard omits visual digit grouping.

The keyboard **Delete** key removes the selection or the next character in the display. It leaves the entry as it is when the caret is at the end. The on-screen **DEL** button works like Backspace. Use **C** to clear the calculation or **CE** to clear the current entry.

### Basic percentages

With no pending operator, **%** divides the displayed value by 100. For example, `50` followed by **%** gives `0.5`. With a pending addition or subtraction, the left operand supplies the base. Entering `200 + 10`, then pressing **%** and **=**, gives `220`.

### Scientific function entry

From the initial zero or after **C**, square root, square and reciprocal select the operand placeholder. Type a number to replace it, or enter the operand before activating the control. After a binary operator, the controls insert their template at the missing operand. For example, enter `2/`, activate reciprocal, then type `4` and press **=** to get `8`.

### Scientific percentages

When an expression ends in a number or a complete group after a binary operator, **%** applies to that trailing operand. For addition and subtraction, the value to the left of the operator supplies the base. For multiplication and division, the calculator divides the trailing operand by 100. For example, `200+10` and `200+(5+5)` both give `220` after **%** and **=**. Likewise, `200-(10)` gives `180`, `200*(10)` gives `20`, and `200/(10)` gives `2000`.

An expression enclosed as a whole is divided by 100, so `(200+10)` gives `2.1`. A trailing function call or power also uses the whole-expression rule unless you explicitly group that operand. For example, `200+sqrt(100)` gives `2.1`, while `200+(sqrt(100))` gives `220`.

## Using the calculator in a quiz

To make the calculator available during a quiz attempt:

1. Turn editing on in the course and add the `Course Calculator` block to the quiz activity page. If the block is already there, check its page placement and visibility.
2. Open the quiz, select `More` (or the three-dot menu) > `Edit settings`.
3. Expand `Appearance` and set `Show blocks during quiz attempts` to `Yes`. Save the quiz settings.

Moodle hides blocks during quiz attempts when this setting is `No`, even if the calculator block is placed on the quiz page. When the quiz requires Safe Exam Browser (SEB), Moodle uses its secure page layout; this layout supports blocks, provided the quiz setting above is enabled. Check the quiz's SEB settings separately and make sure the SEB configuration permits access to your Moodle site.

### Decimal separators in quiz answers

Completed results use a decimal point in every language because a decimal comma can change the value in an English quiz attempt. For example, Moodle can interpret `1,25` as `125`. Changing the interface language during an attempt can leave the question using its original separator.

On Moodle 5.1.8, decimal-point answers kept their intended value at final submission in the English, Finnish and Swedish core questions tested: Numerical, Calculated, Calculated simple and numerical Cloze. In Finnish and Swedish, Immediate feedback's **Check** flagged a point and accepted a comma. STACK validates against the separator configured on the question. Follow the quiz's instructions when entering an answer, and check the required separator in a practice attempt if the quiz uses **Check** or STACK.

## Automated testing

The plugin includes Behat acceptance tests for both modes and PHPUnit tests for the rendered display in English and Finnish. Moodle Plugin CI runs both suites on the four supported Moodle branches with PostgreSQL.

The two-block integration scenario uses Classic on Moodle 5.0–5.2 and Boost on Moodle 5.3, where Classic is no longer bundled. Boost renders the block assigned to Classic's former `side-post` region in its default drawer. The scenario runs the same association, error, status and keyboard assertions in both themes. Hosted CI verifies Finnish in the initialized Behat site before running the suite once. [Moodle 5.3 theme details](https://docs.moodle.org/503/en/admin/setting/themesettingboost)

Current automated coverage includes:

- basic calculations
- grouped number display
- dot decimal output
- `C`, `CE` and `DEL`
- percentage calculations
- memory actions
- scientific square root
- scientific functions and constants using calculator buttons
- block visibility on a quiz activity page
- history rendering
- editing grouped values with the keyboard
- small nonzero results and reuse of scientific notation
- negative operands, exponent precedence and numeric overflow
- teacher permissions and saving calculator mode through the block edit form
- dashboard placement and calculation during a student's quiz attempt
- assistive technology result announcements and input error association
- calculator text contrast against the active Moodle Boost theme

Before running Behat locally, download Finnish (`fi.zip`) from the Moodle language-pack page for your series, such as [Moodle 5.2 language packs](https://download.moodle.org/langpack/5.2/). Extract the archive so the Behat site's effective language directory contains `fi/langconfig.php` and `fi/moodle.php`. For a fixture that resets its dataroot, use a separate directory and configure it in the local test site's `config.php` before Moodle's setup is loaded.

```php
$CFG->langotherroot = '/absolute/path/to/behat-language-packs';
$CFG->behat_extraallowedsettings[] = 'langotherroot';
```

For a fixture where the language directory already survives resets, use the existing location. The bundled plugin translations supply calculator text. The Finnish core pack also supplies the Moodle interface and enables Finnish as a user language.

Run the plugin suite from the Moodle checkout using your configured browser profile.

```bash
vendor/bin/behat --config /path/to/behat.yml --profile=chrome --tags=@block_course_calculator
```

## Manual release smoke checks

- **Accessibility** — In the deployed theme, use Tab and Shift+Tab to reach and leave the display, keypad and history in both modes. Activate controls with Enter and Space, check visible focus and caret placement, and use a supported screen reader to spot-check the input label and a result and error announcement. Confirm that the block fits in the drawer at the zoom level used for the smoke test.
- **Safe Exam Browser** — Use an approved quiz with the deployed SEB configuration and quiz blocks enabled. Confirm that the calculator opens, accepts a calculation and permits error correction. Return focus to the quiz and check that keyboard navigation, zoom and clipboard behavior follow the configured restrictions.

Extended assistive-technology coverage across screen-reader and browser combinations, voice control, and physical-device coverage for touch, mobile keyboards and IME are deferred.

## Development notes

- The block is implemented with Moodle ES modules compiled to AMD
- No external calculator libraries are required
- The calculator does not use JavaScript `eval`
- Calculations use JavaScript floating point numbers. Completed noninteger results display up to ten decimal places, or up to eleven significant digits for very small values. Copying a completed result uses those displayed digits.
- Basic retains the underlying calculation value until the user edits its displayed operand. Scientific retains the underlying value until the user edits the completed result. Scientific continuations and percentage operations write enough digits to keep their precision in the visible expression. Evaluation of an edited expression uses the digits in the input.

## Changes in v2.0.0

- Require Moodle 5.0 and cover Moodle 5.0–5.3 in CI. Moodle 4.x support ends with this release.
- Improve keyboard, caret, selection, clipboard and memory behavior in both modes. Physical Delete follows text-field behavior, and Scientific CE preserves an unfinished function or group prefix when clearing its operand.
- Make Basic standalone percentage divide by 100 and allow the sign control to start a negative right operand.
- In Scientific mode, start typed functions from Clear or a completed result. Square root, square and reciprocal support operand-first entry and select an editable placeholder when an operand is missing. Malformed grouping stays editable inside the unary expression and is rejected on evaluation.
- Retain calculation precision when reusing results and generating Scientific percentage expressions. Improve percentage scaling, exponent handling, trigonometry, powers and error recovery.
- Apply the same Scientific percentage convention to a trailing number and an explicitly grouped trailing operand.
- Improve calculator labels, keyboard focus, live feedback, history semantics, contrast and narrow layouts. Add a visible DEG/RAD selection indicator and update the English and Finnish instructions and announcements.
- Expand regression coverage for number handling, rendering, accessibility and Moodle page integration. Run PHPUnit and provision the Finnish core language pack for Behat in each CI job.

The full tagged suite passed 578 Behat scenarios on Moodle 5.1.8. All seven manual functional smoke tests passed. Windows 11 Narrator checks passed for input labels, button names, results, errors, DEG/RAD pressed states and history announcements. Scientific digit-entry speech and announcement verbosity remain open for follow-up. Testing in actual SEB and extended assistive-technology testing were deferred.

## Changes in v1.0.8

- Allow the block on all Moodle page formats that support blocks, matching the legacy calculator's placement options.

## Changes in v1.0.7

- Fix pasted expression handling and add a visible power button in scientific mode.
- Preserve small nonzero answers, support exponent notation, and correct power,
  unary-minus, keyboard-entry, overflow and tangent edge cases.
- Announce results and errors to assistive technology, associate errors with the
  input, and use semantic lists and named control groups.
- Add Finnish translations, improve focus visibility and reduce-motion support,
  and increase contrast for muted and error text.
- Add Behat coverage for calculations, accessibility, Moodle page integration
  and the legacy calculator protection workflow.

## License

GPL v3 or later
