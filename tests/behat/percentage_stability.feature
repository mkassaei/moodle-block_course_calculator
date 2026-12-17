@block @block_course_calculator @javascript
Feature: Calculator percentages preserve decimal meaning and numerical range
  In order to trust a percentage result
  As a learner
  I need equivalent decimal input and recoverable percentage errors

  Background:
    Given the following "courses" exist:
      | fullname          | shortname |
      | Calculator course | CALC101   |
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      |
    And I am on the "Calculator course" course page logged in as admin

  Scenario Outline: Scientific percentage recognizes equivalent decimal literals
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press the % key
    Then the Course Calculator display should be "<scaled>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press "=" in the Course Calculator block
    Then the Course Calculator display should be "<result>"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression             | scaled           | result |
      | 200+10,5               | 200+21           | 221    |
      | 200+10.5               | 200+21           | 221    |
      | 200+.5                 | 200+1            | 201    |
      | 200+10.                | 200+20           | 220    |
      | 200--10,5              | 200--21          | 221    |
      | 200-,5                 | 200-1            | 199    |
      | 200*10,5               | 200*0.105        | 21     |
      | 200/12,5               | 200/0.125        | 1 600  |
      | (1 000+200)+10,5e+0    | (1 000+200)+126  | 1 326  |
      | 200+1,05E-1            | 200+0.21         | 200.21 |
      | 200+(10,5)             | 200+21           | 221    |
      | -10,5                  | -0.105           | -0.105 |

  Scenario Outline: Scientific percentage scales a complete grouped trailing operand
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "<scaled>"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I press the enter key
    Then the Course Calculator display should be "<result>"
    And the Course Calculator polite status should be "Result: <result>"

    Examples:
      | expression          | scaled  | result  |
      | 200+(5+5)           | 200+20  | 220     |
      | 200+((10))          | 200+20  | 220     |
      | 200+(-10)           | 200+-20 | 180     |
      | 200-(10)            | 200-20  | 180     |
      | 200*(10)            | 200*0.1 | 20      |
      | 200/(10)            | 200/0.1 | 2 000   |
      | 200--(10)           | 200--20 | 220     |
      | 200+(-1E+1)         | 200+-20 | 180     |
      | 200+(sqrt(100))     | 200+20  | 220     |
      | 200+(2^3)           | 200+16  | 216     |

  Scenario Outline: Scientific percentage still scales whole expressions outside the grouped operand convention
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press the % key
    Then the Course Calculator display should be "<result>"
    And the Course Calculator polite status should be "Result: <result>"
    When I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | expression          | result |
      | (200+10)            | 2.1    |
      | 200+sqrt(100)       | 2.1    |
      | 200+2^(3)           | 2.08   |
      | 200+(2)^3           | 2.08   |
      | 200+(3)!            | 2.06   |

  Scenario: Scientific grouped percentage preserves its round-trip value for memory and evaluation
    Given the Course Calculator block mode is "scientific"
    When I type "3000000000000*(1/3)" in the Course Calculator block
    And I press "%" in the Course Calculator block
    Then the Course Calculator copy data should be "3000000000000*0.003333333333333333"
    When I press the following buttons in the Course Calculator block:
      | M+ | = |
    Then the Course Calculator display should be "10000000000"
    When I press the following buttons in the Course Calculator block:
      | C | MR |
    Then the Course Calculator display should be "10000000000"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario Outline: Scientific grouped percentage errors persist until the draft is corrected
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press "%" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "<expression>"
    And I should see "<diagnostic>" in the "Course Calculator" "block"
    And the Course Calculator input should be marked invalid with an error message
    And the Course Calculator input should have an accessible name and error description
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I replace the Course Calculator display with "200+(5+5)" using native text input
    And I press the % key
    And I press the enter key
    Then the Course Calculator display should be "220"
    And the Course Calculator polite status should be "Result: 220"

    Examples:
      | expression         | diagnostic                      |
      | 5E-324/(5E-324)    | Division by zero is not allowed. |
      | 200+(10/0)         | Division by zero is not allowed. |
      | 5E307-(100*5)      | Result is too large.             |

  Scenario Outline: Basic percentage scales large and subnormal values
    Given the Course Calculator block mode is "basic"
    When I type "<base>" in the Course Calculator block
    And I press "<operator>" in the Course Calculator block
    And I type "<rate>" in the Course Calculator block
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "<scaled>"
    And the Course Calculator polite status should be "Percentage value: <scaled>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press "=" in the Course Calculator block
    Then the Course Calculator display should be "<result>"
    And the Course Calculator polite status should be "Result: <result>"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | base     | operator | rate              | scaled            | result            |
      | 5E307    | -        | 100               | 5E+307            | 0                 |
      | 1E308    | +        | 5                 | 5E+306            | 1.05E+308         |
      | 1E308    | +        | 5E-324            | 4.9406564584E-18  | 1E+308            |
      | 5E-324   | +        | 1E308             | 4.9406564584E-18  | 4.9406564584E-18  |
      | 1E-300   | +        | 1E-20             | 1E-322            | 1E-300            |
      | 5E-324   | +        | 50.00000000000001 | 5E-324            | 1E-323            |
      | 200      | -        | 10                | 20                | 180               |

  Scenario Outline: Basic standalone percentage scales the visible operand without creating history
    Given the Course Calculator block mode is "basic"
    When I type "<operand>" in the Course Calculator block
    And I <activation>
    Then the Course Calculator display should be "<scaled>"
    And the Course Calculator polite status should be "Percentage value: <scaled>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | operand | activation                               | scaled  |
      | 50      | press "%" in the Course Calculator block | 0.5     |
      | 1       | press the % key                          | 0.01    |
      | 1E308   | press the % key                          | 1E+306  |
      | 1E-321  | press "%" in the Course Calculator block | 1E-323  |

  Scenario: A new Basic digit replaces the result of a standalone percentage
    Given the Course Calculator block mode is "basic"
    When I press the following buttons in the Course Calculator block:
      | C | 1 | % |
    Then the Course Calculator display should be "0.01"
    When I press the following buttons in the Course Calculator block:
      | 0 | = |
    Then the Course Calculator display should be "0"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Basic memory and continuation retain standalone percentage precision
    Given the Course Calculator block mode is "basic"
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    When I enter "1/3" using the Course Calculator keyboard
    And I press the enter key
    And I press the % key
    Then the Course Calculator display should be "0.0033333333"
    When I press the following buttons in the Course Calculator block:
      | M+ | C | MR |
    Then the Course Calculator display should be "0.0033333333"
    When I enter "*3000000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "10000000000"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Basic standalone percentage errors clear after editing the operand
    Given the Course Calculator block mode is "basic"
    When I replace the Course Calculator display with "1E309" using native text input
    And I press the % key
    Then the Course Calculator display should be "1E309"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Result is too large." in the "Course Calculator" "block"
    When I replace the Course Calculator display with "50" using native text input
    And I press the % key
    Then the Course Calculator display should be "0.5"
    And the Course Calculator polite status should be "Percentage value: 0.5"

  Scenario Outline: Scientific percentage scales large and subnormal values
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "<scaled>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press "=" in the Course Calculator block
    Then the Course Calculator display should be "<result>"
    And the Course Calculator polite status should be "Result: <result>"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression                                    | scaled                                      | result                  |
      | 5E307-100                                     | 5E307-5E+307                                | 0                       |
      | 1E308+5                                       | 1E308+5E+306                                | 1.05E+308               |
      | 5E-324+1E308                                  | 5E-324+4.9406564584124655E-18               | 4.9406564584E-18        |
      | 1E-300+1E-20                                  | 1E-300+1E-322                               | 1E-300                  |
      | 5E-324+50.00000000000001                      | 5E-324+5E-324                               | 1E-323                  |
      | 7.475914932035655E236+2.4046463224974294E73    | 7.475914932035655E236+1.7976931348623157E+308 | 1.7976931348623157E+308 |

  Scenario: Scientific percentage of a completed third keeps enough digits for continuation
    Given the Course Calculator block mode is "scientific"
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "0.3333333333"
    When I press "%" in the Course Calculator block
    Then the Course Calculator display should be "0.003333333333333333"
    When I enter "*3000000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "10000000000"

  Scenario: Native editing determines the value of a generated Scientific percentage draft
    Given the Course Calculator block mode is "scientific"
    When I type "(1/3)" in the Course Calculator block
    And I press the % key
    And I press the % key
    Then the Course Calculator display should be "0.00003333333333333333"
    When I replace the Course Calculator display with "0.00003333333333333330" using native text input
    And I enter "*300000000000000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "9999999999999990"

  Scenario Outline: Scientific percentage retains small nonzero values until Equals
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press the % key
    Then the Course Calculator display should be "<draft>"
    When I press the enter key
    Then the Course Calculator display should be "<result>"
    And the Course Calculator polite status should be "Result: <result>"

    Examples:
      | expression       | draft           | result          |
      | 1-99.999999996   | 1-0.99999999996 | 4.000000331E-11 |
      | 1-9.9999999996E1 | 1-0.99999999996 | 4.000000331E-11 |
      | 1E-321          | 1E-323          | 1E-323          |

  Scenario: Scientific final percentage overflow retains the draft until a native correction
    Given the Course Calculator block mode is "scientific"
    When I type "5E307+300" in the Course Calculator block
    And I press the % key
    And I press the enter key
    Then the Course Calculator display should be "5E307+300"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Result is too large." in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I replace the Course Calculator display with "5E307+100" using native text input
    And I press the % key
    And I press the enter key
    Then the Course Calculator display should be "1E+308"
    And the Course Calculator polite status should be "Result: 1E+308"

  Scenario Outline: Equals preserves a genuine percentage overflow until correction
    Given the Course Calculator block mode is "<mode>"
    When I type "7" in the Course Calculator block
    And I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator polite status should be "Result: 8"
    When I type "5E307" in the Course Calculator block
    And I enter "-500" using the Course Calculator keyboard
    And I record Course Calculator status messages
    And I press the % key
    Then the Course Calculator input should be marked invalid with an error message
    And I should see "Result is too large." in the "Course Calculator" "block"
    When I press the left key
    And I press the enter key
    Then the Course Calculator display should be "<draft>"
    And the Course Calculator input should be marked invalid with an error message
    And the Course Calculator input should have an accessible name and error description
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |
    When I press "CE" in the Course Calculator block
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "100" using the Course Calculator keyboard
    And I press the % key
    And I press the enter key
    Then the Course Calculator display should be "0"
    And the Course Calculator polite status should be "Result: 0"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | mode       | draft     |
      | basic      | 500       |
      | scientific | 5E307-500 |

  Scenario: Scientific Equals does not bypass a zero divisor created by percentage
    Given the Course Calculator block mode is "scientific"
    And I type "5E-324/5E-324" in the Course Calculator block
    And I record Course Calculator status messages
    When I press "%" in the Course Calculator block
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "5E-324/5E-324"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Division by zero is not allowed." in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |
    When I type "1/2" in the Course Calculator block
    And I press the % key
    And I press the enter key
    Then the Course Calculator display should be "50"
    And the Course Calculator polite status should be "Result: 50"

  Scenario: Finnish Scientific comma decimals support repeated percentage operations
    Given the Course Calculator block mode is "scientific"
    And the Finnish language pack is available locally
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    When I replace the Course Calculator display with "200+10,5" using native text input
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "200+21"
    When I press the % key
    And I press the enter key
    Then the Course Calculator display should be "242"
    And the Course Calculator polite status should be "Tulos: 242"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Finnish Scientific grouped percentage keeps decimal comma input and repeat behavior
    Given the Course Calculator block mode is "scientific"
    And the Finnish language pack is available locally
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    When I replace the Course Calculator display with "200+((5,25+5,25))" using native text input
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "200+21"
    When I press the % key
    And I press the enter key
    Then the Course Calculator display should be "242"
    And the Course Calculator polite status should be "Tulos: 242"

  Scenario: Finnish Scientific percentage retains the digits needed for cancellation
    Given the Course Calculator block mode is "scientific"
    And the Finnish language pack is available locally
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    When I replace the Course Calculator display with "1-99,999999996" using native text input
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "1-0.99999999996"
    When I press the enter key
    Then the Course Calculator display should be "4.000000331E-11"
    And the Course Calculator polite status should be "Tulos: 4.000000331E-11"
