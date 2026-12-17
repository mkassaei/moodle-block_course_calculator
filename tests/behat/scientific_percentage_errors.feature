@block @block_course_calculator @javascript
Feature: Scientific percentage validates the calculation and retains its errors
  In order to correct an undefined percentage calculation
  As a learner
  I need the error to remain associated with the expression until I edit it

  Background:
    Given I log in as "admin"
    And I am on site homepage
    And I turn editing mode on
    And I add the "Course Calculator" block
    And the Course Calculator block mode is "scientific"
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"

  Scenario Outline: Both percentage controls reject division by zero
    When I type "<expression>" in the Course Calculator block
    And I <activation>
    Then the Course Calculator display should be "<expression>"
    And the Course Calculator copy data should be "<expression>"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Division by zero is not allowed. Use a nonzero divisor." in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression | activation                               |
      | 1/0        | press "%" in the Course Calculator block |
      | 1/0        | press the % key                          |
      | (1/0)      | press "%" in the Course Calculator block |
      | (1/0)      | press the % key                          |

  Scenario: Navigation and no-op deletion keep the percentage error until a correction
    When I enter "1/0" using the Course Calculator keyboard
    And I press the % key
    And I press the home key
    And I press the backspace key
    And I press "DEL" in the Course Calculator block
    And I press the end key
    And I press the left key
    And I press the shift right key
    Then the Course Calculator display should be "1/0"
    And the Course Calculator input should be marked invalid with an error message
    When I press the % key
    Then I should see "Division by zero is not allowed. Use a nonzero divisor." in the "Course Calculator" "block"
    And the Course Calculator input should be marked invalid with an error message
    When I press the 2 key
    Then the Course Calculator display should be "1/2"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press the % key
    And I press the enter key
    Then the Course Calculator display should be "50"
    And the Course Calculator operation should be "1/0.02 ="

  Scenario: Pasting the same expression keeps its error and native replacement clears it
    When I type "(1/0)" in the Course Calculator block
    And I press "%" in the Course Calculator block
    And I type "(1/0)" in the Course Calculator block
    Then the Course Calculator input should be marked invalid with an error message
    When I replace the Course Calculator display with "200+10" using native text input
    Then the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press "%" in the Course Calculator block
    Then the Course Calculator display should be "200+20"
    When I press "=" in the Course Calculator block
    Then the Course Calculator display should be "220"

  Scenario: A failed percentage on a directly assigned expression preserves memory and history
    When I type "7"
    And I press "M+" in the Course Calculator block
    And I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "8"
    When the Course Calculator display value changes to "1/0" without an input event
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "1/0"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I press the following buttons in the Course Calculator block:
      | C | MR |
    Then the Course Calculator display should be "7"

  Scenario Outline: Percentage preserves a draft that cannot be used for a calculation
    When the Course Calculator display value changes to "<draft>" without an input event
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "<draft>"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "<error>" in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | draft   | error                  |
      | 1 2     | Invalid number.        |
      |         | Invalid expression.    |
      | 1/      | Invalid expression.    |
      | 1E308/1 | Result is too large.   |

  Scenario Outline: Contextual and whole-expression percentage transformations give the expected results
    When I type "<expression>" in the Course Calculator block
    And I press the % key
    Then the Course Calculator display should be "<scaled>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | expression | scaled    | result |
      | 0          | 0         | 0      |
      | 200+10     | 200+20    | 220    |
      | 200-10     | 200-20    | 180    |
      | 200*10     | 200*0.1   | 20     |
      | 200/10     | 200/0.1   | 2 000  |
      | 200+(10)   | 200+20    | 220    |
      | (20+5)     | 0.25      | 0.25   |
      | (20+5)+4   | (20+5)+1  | 26     |
