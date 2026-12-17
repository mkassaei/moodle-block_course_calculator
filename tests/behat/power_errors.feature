@block @block_course_calculator @javascript
Feature: Calculator powers distinguish real domain errors from overflow
  In order to correct invalid calculations
  As a learner
  I need power errors to describe the actual failure

  Background:
    Given the following "courses" exist:
      | fullname          | shortname |
      | Calculator course | CALC101   |
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      |
    And I am on the "Calculator course" course page logged in as admin

  Scenario Outline: Scientific power evaluation reports the appropriate error
    Given the Course Calculator block mode is "scientific"
    And I type "<expression>" in the Course Calculator block
    And I record Course Calculator status messages
    When I press "=" in the Course Calculator block
    Then I should see "<error>" in the "Course Calculator" "block"
    And the Course Calculator input should be marked invalid with an error message
    And the Course Calculator input should have an accessible name and error description
    And the Course Calculator display should be "<expression>"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |

    Examples:
      | expression     | error                                                    |
      | (-2)^0.5       | Value is outside the valid function range.               |
      | pow(-2;0.5)    | Value is outside the valid function range.               |
      | pow(-8;1/3)    | Value is outside the valid function range.               |
      | 0^-1           | Division by zero is not allowed. Use a nonzero divisor.  |
      | pow(0;-1)      | Division by zero is not allowed. Use a nonzero divisor.  |
      | pow(-0;-0.5)   | Division by zero is not allowed. Use a nonzero divisor.  |
      | 2^1024         | Result is too large.                                     |
      | pow(-2;1025)   | Result is too large.                                     |
      | 0^1E309        | Result is too large.                                     |
      | pow(-2;)       | Invalid expression.                                      |
      | unknown(2)^3   | Unknown function.                                        |

  Scenario Outline: Scientific valid powers preserve binary64 boundaries and precedence
    Given the Course Calculator block mode is "scientific"
    When I type "<expression>" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "<result>"
    And the Course Calculator polite status should be "Result: <result>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression                 | result  |
      | (-2)^3                     | -8      |
      | pow(-2;-3)                 | -0.125  |
      | pow(25;0.5)                | 5       |
      | 0^0.5                      | 0       |
      | 0^0                        | 1       |
      | pow(0;0)                   | 1       |
      | 2^-1074                    | 5E-324  |
      | pow(2;-1075)               | 0       |
      | pow(-2;-1073)              | -1E-323 |
      | (-1)^9007199254740991     | -1      |
      | pow(-1;9007199254740993)  | 1       |
      | -2^2                       | -4      |
      | (-2)^2                     | 4       |
      | 2^3^2                      | 512     |

  Scenario: Basic square reports genuine overflow and square root reports a domain error
    Given the Course Calculator block mode is "basic"
    When I type "-3" in the Course Calculator block
    And I click on ".block_course_calculator button[data-action='unary'][data-value='square']" "css_element"
    Then the Course Calculator display should be "9"
    And the Course Calculator polite status should be "Result: 9"
    When I type "1E200" in the Course Calculator block
    And I record Course Calculator status messages
    And I click on ".block_course_calculator button[data-action='unary'][data-value='square']" "css_element"
    Then I should see "Result is too large." in the "Course Calculator" "block"
    And the Course Calculator display should be "1E200"
    When I type "-2" in the Course Calculator block
    And I press "sqrt" in the Course Calculator block
    Then I should see "Value is outside the valid function range." in the "Course Calculator" "block"
    And the Course Calculator input should be marked invalid with an error message
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |

  Scenario: Scientific square and pow buttons use the same power rules as expression entry
    Given the Course Calculator block mode is "scientific"
    When I type "-3" in the Course Calculator block
    And I click on ".block_course_calculator button[data-action='unary'][data-value='square']" "css_element"
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "9"
    And the Course Calculator polite status should be "Result: 9"
    When I type "-2" in the Course Calculator block
    And I press "pow" in the Course Calculator block
    And I paste "0.5)" at the cursor in the Course Calculator block
    And I record Course Calculator status messages
    And I press the enter key
    Then the Course Calculator display should be "pow(-2;0.5)"
    And I should see "Value is outside the valid function range." in the "Course Calculator" "block"
    And the Course Calculator input should be marked invalid with an error message
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |
    When I replace the Course Calculator display with "pow(-2;-3)" using native text input
    And I press the enter key
    Then the Course Calculator display should be "-0.125"
    And the Course Calculator polite status should be "Result: -0.125"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Finnish power errors retain their distinct meanings and allow correction
    Given the Course Calculator block mode is "scientific"
    And the Finnish language pack is available locally
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    And I type "(-2)^0,5" in the Course Calculator block
    And I record Course Calculator status messages
    When I press "=" in the Course Calculator block
    Then I should see "Arvo ei ole funktion määrittelyalueella." in the ".block_course_calculator [role='alert']" "css_element"
    And the Course Calculator input should have an accessible name and error description
    When I replace the Course Calculator display with "pow(0;-1)" using native text input
    And I press the enter key
    Then I should see "Nollalla jakaminen ei ole sallittua." in the ".block_course_calculator [role='alert']" "css_element"
    When I replace the Course Calculator display with "2^1024" using native text input
    And I press the enter key
    Then I should see "Tulos on liian suuri." in the ".block_course_calculator [role='alert']" "css_element"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |
    When I replace the Course Calculator display with "pow(25;0,5)" using native text input
    And I press the enter key
    Then the Course Calculator display should be "5"
    And the Course Calculator polite status should be "Tulos: 5"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
