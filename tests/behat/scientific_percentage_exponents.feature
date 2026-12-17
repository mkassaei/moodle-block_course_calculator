@block @block_course_calculator @javascript
Feature: Scientific percentage uses complete exponent literals
  In order to calculate with very large or small operands
  As a learner
  I need percentage to keep each exponent sign with its number

  Background:
    Given I log in as "admin"
    And I am on site homepage
    And I turn editing mode on
    And I add the "Course Calculator" block
    And the Course Calculator block mode is "scientific"
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"

  Scenario Outline: Percentage scales a numeric literal or trailing operand without splitting its exponent
    When I type "<expression>" in the Course Calculator block
    And I <activation>
    Then the Course Calculator display should be "<scaled>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I press the enter key
    Then the Course Calculator display should be "<result>"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression     | activation                               | scaled       | result      |
      | 1E-7           | press the % key                          | 9.999999999999999E-10 | 1E-9        |
      | 1e-7           | press "%" in the Course Calculator block | 9.999999999999999E-10 | 1E-9        |
      | 1E+7           | press "%" in the Course Calculator block | 100 000      | 100 000     |
      | 1E7            | press the % key                          | 100 000      | 100 000     |
      | 2.5E-3         | press the % key                          | 0.000025     | 0.000025    |
      | -2.5E-3        | press "%" in the Course Calculator block | -0.000025    | -0.000025   |
      | 200+1E-7       | press the % key                          | 200+2E-7     | 200.0000002 |
      | 200+1E+1       | press "%" in the Course Calculator block | 200+20       | 220         |
      | 200-1E+1       | press the % key                          | 200-20       | 180         |
      | 200*1E+1       | press "%" in the Course Calculator block | 200*0.1      | 20          |
      | 200/1E+1       | press the % key                          | 200/0.1      | 2 000       |
      | 10+20          | press the % key                          | 10+2         | 12          |
      | 200+1E1        | press "%" in the Course Calculator block | 200+20       | 220         |
      | 200+-1E+1      | press the % key                          | 200+-20      | 180         |
      | 200+2,5E-1     | press "%" in the Course Calculator block | 200+0.5      | 200.5       |
      | 200+1 000E-2   | press the % key                          | 200+20       | 220         |
      | 200+(1E+1)     | press "%" in the Course Calculator block | 200+20       | 220         |
      | pow(2;3)+1E+1  | press the % key                          | pow(2;3)+0.8 | 8.8         |
      | e*1E+2         | press the % key                          | e*1          | 2.7182818285 |
      | 2e - 1         | press "%" in the Course Calculator block | 0.002        | 0.002       |

  Scenario Outline: Invalid exponent operands preserve the draft and report the existing error
    When the Course Calculator display value changes to "<expression>" without an input event
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "<expression>"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "<error>" in the "Course Calculator" "block"
    When I press the home key
    And I press the backspace key
    And I press the % key
    Then the Course Calculator display should be "<expression>"
    And the Course Calculator input should be marked invalid with an error message
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression | error                                |
      | 1E         | Complete the exponent with a digit   |
      | 1E+        | Complete the exponent with a digit   |
      | 1E-        | Complete the exponent with a digit   |
      | 1/0E-7     | Division by zero is not allowed.     |
      | 1 2E+7     | Invalid number.                      |
      | 1E7.2      | Invalid expression.                  |

  Scenario: Percentage uses the exponent after a native edit and a managed sign replacement
    When I type "1E-" in the Course Calculator block
    And I press the % key
    Then the Course Calculator input should be marked invalid with an error message
    When I replace the Course Calculator display with "1E+7" using native text input
    And I press the left key
    And I press the shift left key
    And I enter "-" using the Course Calculator keyboard
    Then the Course Calculator display should be "1E-7"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press the % key
    Then the Course Calculator display should be "9.999999999999999E-10"

  Scenario: Percentage works on a recalled exponent value and its next result
    When I type "1E-7" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    And I type "6*7" in the Course Calculator block
    And I press "=" in the Course Calculator block
    And I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "1E-7"
    When I press "%" in the Course Calculator block
    Then the Course Calculator display should be "9.999999999999999E-10"
    When I press "=" in the Course Calculator block
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "9.999999999999998E-12"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
