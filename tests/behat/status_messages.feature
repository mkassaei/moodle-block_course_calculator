@block @block_course_calculator @javascript @a11y10
Feature: Course Calculator results and actions update the polite status
  In order to know when a calculation or memory action completes
  As a learner using assistive technology
  I need feedback in the status region while I keep my place in the calculator

  Background:
    Given the following "courses" exist:
      | fullname          | shortname |
      | Calculator course | CALC101   |
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion | defaultweight |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | 0             |
    And I am on the "Calculator course" course page logged in as admin

  Scenario: Basic Equals publishes each completed result even when it repeats
    Given I record Course Calculator status messages
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "12+0" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator polite status should be "Result: 12"
    When I press the enter key
    Then the recorded Course Calculator status messages should be:
      | Result: 12 |
      | Result: 12 |
    And the Course Calculator display should be "12"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"

  Scenario Outline: Basic computed operands publish status feedback
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "<input>" using the Course Calculator keyboard
    And I press "<button>" in the Course Calculator block
    Then the Course Calculator display should be "<value>"
    And the Course Calculator polite status should be "<message>"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"

    Examples:
      | input  | button     | value | message              |
      | 9      | sqrt       | 3     | Result: 3            |
      | 4      | square     | 16    | Result: 16           |
      | 4      | reciprocal | 0.25  | Result: 0.25         |
      | 200+10 | %          | 20    | Percentage value: 20 |

  Scenario: Scientific expression construction stays quiet until evaluation
    Given the Course Calculator block mode is "scientific"
    And I record Course Calculator status messages
    When I type "9" in the Course Calculator block
    And I press "sqrt" in the Course Calculator block
    Then the Course Calculator display should be "sqrt(9)"
    And the recorded Course Calculator status messages should be:
      | |
    When I press the enter key
    Then the Course Calculator polite status should be "Result: 3"
    When I record Course Calculator status messages
    And I type "200+10" in the Course Calculator block
    And I press the % key
    Then the Course Calculator display should be "200+20"
    And the recorded Course Calculator status messages should be:
      | |
    When I type "50" in the Course Calculator block
    And I press the % key
    Then the Course Calculator display should be "0.5"
    And the Course Calculator polite status should be "Result: 0.5"

  Scenario: Rapid operations replace or cancel pending results
    Given I record Course Calculator status messages
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "2+3" using the Course Calculator keyboard
    Then the Course Calculator pending descriptions should be in order:
      | 2, Add. |
    When I activate the following Course Calculator actions in one browser task:
      | evaluate | |
      | clear    | |
    Then the Course Calculator display should be "0"
    And the recorded Course Calculator status messages should be:
      | |
    When I enter "2+3" using the Course Calculator keyboard
    And I activate the following Course Calculator actions in one browser task:
      | evaluate |   |
      | insert   | + |
      | insert   | 4 |
      | evaluate |   |
    Then the recorded Course Calculator status messages should be:
      | Result: 9 |
    When I record Course Calculator status messages
    And I enter "+1" using the Course Calculator keyboard
    And I activate the following Course Calculator actions in one browser task:
      | evaluate |   |
      | insert   | / |
      | insert   | 0 |
      | evaluate |   |
    Then the Course Calculator input should be marked invalid with an error message
    And the Course Calculator pending descriptions should be in order:
      | 10, Divide. |
    And the recorded Course Calculator status messages should be:
      | |
    When I press "CE" in the Course Calculator block
    And I press the 2 key
    And I press the enter key
    Then the Course Calculator polite status should be "Result: 5"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"

  Scenario Outline: Memory completion and overflow recovery update status in both modes
    Given the Course Calculator block mode is "<mode>"
    When I press "MR" in the Course Calculator block
    Then the Course Calculator polite status should be "Memory is empty."
    When I type "1E308" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    Then the Course Calculator polite status should be "Memory: 1E+308"
    When I record Course Calculator status messages
    And I press "M+" in the Course Calculator block
    Then the Course Calculator input should be marked invalid with an error message
    And the recorded Course Calculator status messages should be:
      | |
    When I press "M-" in the Course Calculator block
    Then the Course Calculator polite status should be "Memory: 0"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press "C" in the Course Calculator block
    And I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "0"
    And the Course Calculator polite status should be "Memory recalled."
    When I press "MC" in the Course Calculator block
    Then the Course Calculator polite status should be "Memory cleared."

    Examples:
      | mode       |
      | basic      |
      | scientific |

  Scenario: Scientific memory feedback preserves an unrelated calculation error
    Given the Course Calculator block mode is "scientific"
    When I type "1E308/1" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    And I press the % key
    Then the Course Calculator input should be marked invalid with an error message
    When I press "M-" in the Course Calculator block
    Then the Course Calculator polite status should be "Memory: 0"
    And the Course Calculator input should be marked invalid with an error message

  Scenario: Clearing history publishes feedback while retaining keyboard focus
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "2+3" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator history should contain "2+3"
    When I set the focus on the ".block_course_calculator button[data-action='history-clear']" "css_element"
    And I press the space key
    Then the Course Calculator polite status should be "History cleared."
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the focused element is ".block_course_calculator button[data-action='history-clear']" "css_element"

  Scenario: Finnish statuses stay localized and independent across calculators
    Given the Finnish language pack is available locally
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion | defaultweight |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | 1             |
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "2+3" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator polite status should be "Tulos: 5"
    When I set the focus on the ".block_course_calculator ~ .block_course_calculator button[data-action='memory-recall']" "css_element"
    And I press the space key
    Then the Course Calculator polite statuses should be in order:
      | Tulos: 5         |
      | Muisti on tyhjä. |
    And the focused element is ".block_course_calculator ~ .block_course_calculator button[data-action='memory-recall']" "css_element"
