@block @block_course_calculator @javascript
Feature: Scientific operators respect the position being edited
  In order to correct part of an expression
  As a learner
  I need keyboard and keypad operators to use the current caret or selection

  Background:
    Given the following "courses" exist:
      | fullname          | shortname |
      | Calculator course | CALC101   |
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion | defaultweight | configdata                                                                         |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | 0             | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
    And I am on the "Calculator course" course page logged in as admin
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"

  Scenario Outline: An operator inserted inside a draft preserves its trailing operator
    When I replace the Course Calculator display with "12+" using native text input
    And I press the home key
    And I press the right key
    And I <activation>
    Then the Course Calculator display should be "1*2+"
    And the Course Calculator copy data should be "1*2+"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    When I press the 0 key
    Then the Course Calculator display should be "1*02+"
    When I press the backspace key
    And I press the end key
    And I press the 3 key
    And I press the enter key
    Then the Course Calculator display should be "5"
    And the Course Calculator history should contain "1*2+3"

    Examples:
      | activation                                     |
      | enter "*" using the Course Calculator keyboard |
      | press "*" in the Course Calculator block       |

  Scenario Outline: Operators at the end keep trailing replacement and unary minus behavior
    When I type "12+" in the Course Calculator block
    And I <activation>
    Then the Course Calculator display should be "<edited>"
    When I press the 3 key
    And I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | activation                                     | edited | result |
      | enter "+" using the Course Calculator keyboard | 12+    | 15     |
      | enter "-" using the Course Calculator keyboard | 12+-   | 9      |
      | press "*" in the Course Calculator block       | 12*    | 36     |
      | enter "/" using the Course Calculator keyboard | 12/    | 4      |
      | press the ^ key                                | 12^    | 1 728  |
      | press "^" in the Course Calculator block       | 12^    | 1 728  |

  Scenario: A keypad operator replaces the selected operator within an expression
    When I type "12+3" in the Course Calculator block
    And I press the left key
    And I press the shift left key
    And I press "*" in the Course Calculator block
    Then the Course Calculator display should be "12*3"
    When I press the enter key
    Then the Course Calculator display should be "36"

  Scenario: Unary minus can be inserted at the beginning of a parenthesized draft
    When I type "(2+3)*" in the Course Calculator block
    And I press the home key
    And I enter "-" using the Course Calculator keyboard
    Then the Course Calculator display should be "-(2+3)*"
    When I press the end key
    And I press the 2 key
    And I press the enter key
    Then the Course Calculator display should be "-10"

  Scenario: An operator beside a generated grouping separator uses the digit boundary
    When I type "1234+" in the Course Calculator block
    Then the Course Calculator display should be "1 234+"
    When I press the home key
    And I press the right key
    And I press the right key
    And I press "*" in the Course Calculator block
    Then the Course Calculator display should be "1*234+"
    And the Course Calculator copy data should be "1*234+"
    When I press the end key
    And I press the 6 key
    And I press the enter key
    Then the Course Calculator display should be "240"

  Scenario: Editing an exponent sign keeps the trailing addition operator
    When I type "2.5E-2+" in the Course Calculator block
    And I press the left key
    And I press the left key
    And I press the shift left key
    And I enter "+" using the Course Calculator keyboard
    Then the Course Calculator display should be "2.5E+2+"
    When I press the end key
    And I press the 1 key
    And I press the enter key
    Then the Course Calculator display should be "251"

  Scenario: After Equals an operator can continue the result or edit the selected digits
    When I type "120+3" in the Course Calculator block
    And I press the enter key
    And I enter "+" using the Course Calculator keyboard
    And I press the 1 key
    And I press the enter key
    Then the Course Calculator display should be "124"
    When I press the left key
    And I press the shift left key
    And I press "*" in the Course Calculator block
    Then the Course Calculator display should be "1*4"
    When I press the 2 key
    And I press the enter key
    Then the Course Calculator display should be "24"
    And the Course Calculator history should contain "1*24"

  Scenario: A no-op preserves the error until an operator changes the expression
    When I type "12+" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    When I enter "+" using the Course Calculator keyboard
    Then the Course Calculator input should be marked invalid with an error message
    When I press the home key
    And I press the right key
    And I enter "*" using the Course Calculator keyboard
    Then the Course Calculator display should be "1*2+"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: A selected decimal expression remains editable in Finnish
    Given the Finnish language pack is available locally
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    When I type "2,5+2" in the Course Calculator block
    And I press the left key
    And I press the shift left key
    And I press "*" in the Course Calculator block
    Then the Course Calculator display should be "2.5*2"
    When I press the enter key
    Then the Course Calculator display should be "5"

  Scenario: Editing an operator affects only the focused calculator
    Given the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion | defaultweight | configdata                                                                         |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | 1             | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
    And I reload the page
    And I set the focus on the ".block_course_calculator ~ .block_course_calculator [data-region='display']" "css_element"
    And I enter "9+" using the Course Calculator keyboard
    When I replace the Course Calculator display with "12+" using native text input
    And I press the home key
    And I press the right key
    And I press "*" in the Course Calculator block
    Then the Course Calculator displays should be in order:
      | 1*2+ |
      | 9+   |
