@block @block_course_calculator @javascript
Feature: Scientific calculations use the current display after native editing
  In order to trust the result of an edited calculation
  As a learner
  I need the calculator to evaluate the expression I can see

  Background:
    Given I log in as "admin"
    And I am on site homepage
    And I turn editing mode on
    And I add the "Course Calculator" block
    And the Course Calculator block mode is "scientific"

  Scenario: Native Cut, Undo and Redo synchronize with Equals
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "12+34" using the Course Calculator keyboard
    And I press the shift left key
    And I press the ctrl x key
    Then the Course Calculator display should be "12+3"
    When I press the ctrl z key
    Then the Course Calculator display should be "12+34"
    When I press the ctrl y key
    Then the Course Calculator display should be "12+3"
    When I press the enter key
    Then the Course Calculator display should be "15"
    And the Course Calculator operation should be "12+3 ="

  Scenario: A keypad edit after Cut uses the remaining text
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I type "12"
    And I press the shift left key
    And I press the ctrl x key
    And I press "3" in the Course Calculator block
    Then the Course Calculator display should be "13"
    When I press the enter key
    Then the Course Calculator display should be "13"

  Scenario: Direct keyboard entry keeps a native function argument separator
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I press the ctrl a key
    And I type "pow(2;3)"
    And I press the enter key
    Then the Course Calculator display should be "8"
    And the Course Calculator operation should be "pow(2;3) ="

  Scenario: An invalid visible expression cannot create a stale result
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I type "12"
    And the Course Calculator display value changes to "abc" without an input event
    And I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    And the Course Calculator display should be "abc"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When the Course Calculator display value changes to "7+8" without an input event
    And I press the enter key
    Then the Course Calculator display should be "15"
    And the Course Calculator operation should be "7+8 ="
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"

  Scenario: Scientific percentage uses an expression set without an input event
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I type "20"
    And the Course Calculator display value changes to "80" without an input event
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "0.8"

  Scenario: Memory add uses the visible expression set without an input event
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I type "12"
    And the Course Calculator display value changes to "7+1" without an input event
    And I press the following buttons in the Course Calculator block:
      | M+ | C | MR |
    Then the Course Calculator display should be "8"

  Scenario: Cutting the invalid operand clears the error and allows correction
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "1/0" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    When I press the shift left key
    And I press the ctrl x key
    Then the Course Calculator display should be "1/"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press the 2 key
    And I press the enter key
    Then the Course Calculator display should be "0.5"

  Scenario: Cutting the entire previous result leaves no expression to evaluate
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "6*7" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "42"
    When I press the ctrl a key
    And I press the ctrl x key
    And I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    And the Course Calculator display should be ""
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Backspace after a pasted leading decimal removes the last digit
    When I paste ".5" at the cursor in the Course Calculator block
    Then the Course Calculator display should be "0.5"
    When I press the end key
    And I press the backspace key
    Then the Course Calculator display should be "."
    When I press the 7 key
    And I press the enter key
    Then the Course Calculator display should be "0.7"

  Scenario: Replacing a selection spanning a group separator edits the intended digits
    When I paste "12345" at the cursor in the Course Calculator block
    Then the Course Calculator display should be "12 345"
    When I press the end key
    And I press the left key
    And I press the left key
    And I press the shift left key
    And I press the shift left key
    And I press the shift left key
    And I press the 9 key
    Then the Course Calculator display should be "1 945"
    When I press the enter key
    Then the Course Calculator operation should be "1 945 ="

  Scenario Outline: An IME candidate key delivered after compositionend keeps the committed expression
    When I simulate committing "7+8" with the late IME key "<key>" in the Course Calculator block
    Then the Course Calculator display should be "7+8"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I press the enter key
    Then the Course Calculator display should be "15"

    Examples:
      | key    |
      | Enter  |
      | Escape |

  Scenario Outline: Replacing a digit in a completed result preserves the other digits
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "120+3" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "123"
    When I press the <position> key
    And I press the shift <direction> key
    And I press the 9 key
    Then the Course Calculator display should be "<edited>"
    And the Course Calculator copy data should be "<edited>"
    When I press the end key
    And I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "<result>"
    And the Course Calculator operation should be "<edited>+1 ="
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | position | direction | edited | result |
      | home     | right     | 923    | 924    |
      | left     | left      | 193    | 194    |
      | end      | left      | 129    | 130    |

  Scenario: Backspace edits the result used by the next operator
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "120+3" using the Course Calculator keyboard
    And I press the enter key
    And I press the backspace key
    Then the Course Calculator display should be "12"
    And the Course Calculator copy data should be "12"
    When I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "13"
    And the Course Calculator operation should be "12+1 ="

  Scenario: Scientific keyboard Delete removes the next character and preserves the caret
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "12+34" using the Course Calculator keyboard
    And I press the home key
    And I press the right key
    And I press the delete key
    Then the Course Calculator display should be "1+34"
    When I press the 9 key
    Then the Course Calculator display should be "19+34"
    When I press the enter key
    Then the Course Calculator display should be "53"

  Scenario: Scientific keyboard Delete respects visual grouping and deletes a selected range
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "12345+1" using the Course Calculator keyboard
    And I press the home key
    And I press the right key
    And I press the right key
    And I press the shift right key
    And I press the delete key
    Then the Course Calculator display should be "12 345+1"
    When I press the shift right key
    And I press the shift right key
    And I press the shift right key
    And I press the delete key
    Then the Course Calculator display should be "125+1"
    When I press the 9 key
    Then the Course Calculator display should be "1 295+1"
    When I press the enter key
    Then the Course Calculator display should be "1296"

  Scenario: Scientific keyboard Delete leaves an empty draft when deleting the entire result
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "12+34" using the Course Calculator keyboard
    And I press the enter key
    And I press the ctrl a key
    And I press the delete key
    Then the Course Calculator display should be ""
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    And the Course Calculator history should contain "12+34"
    When I enter "9" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "9"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Scientific keyboard Delete at the end preserves the error until the draft is edited
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "1/0" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    When I press the delete key
    Then the Course Calculator display should be "1/0"
    And I should see "Division by zero is not allowed. Use a nonzero divisor." in the "Course Calculator" "block"
    When I press "DEL" in the Course Calculator block
    Then the Course Calculator display should be "1/"
    When I enter "2" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "0.5"

  Scenario: Scientific keyboard Delete at the end preserves completed-result precision
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "1/3" using the Course Calculator keyboard
    And I press the enter key
    And I press the delete key
    Then the Course Calculator display should be "0.3333333333"
    When I enter "*30000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "10000000000"

  Scenario Outline: New entry and operator continuation use an unchanged result appropriately
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "120+3" using the Course Calculator keyboard
    And I press the enter key
    And I enter "<entry>" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "<result>"
    And the Course Calculator operation should be "<operation> ="

    Examples:
      | entry | result | operation |
      | 9     | 9      | 9         |
      | +1    | 124    | 123+1     |

  Scenario: Recalling memory replaces a completed result and the recalled number can be reused
    When I type "789" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    And I type "6*7" in the Course Calculator block
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "42"
    When I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "789"
    And the Course Calculator copy data should be "789"
    When I press the following buttons in the Course Calculator block:
      | + | 1 | = |
    Then the Course Calculator display should be "790"
    And the Course Calculator operation should be "789+1 ="
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Memory recall inserts into an expression or replaces its selected operand
    When I type "789" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    And I type "2+" in the Course Calculator block
    And I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "2+789"
    When I type "9+4" in the Course Calculator block
    And I press the shift left key
    And I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "9+789"
    When I press "=" in the Course Calculator block
    Then the Course Calculator display should be "798"

  Scenario: Consecutive managed and native edits supply the current argument to a function
    When I set the focus on the ".block_course_calculator [data-region='display']" "css_element"
    And I enter "120+3" using the Course Calculator keyboard
    And I press the enter key
    And I press the ctrl a key
    And I press the 8 key
    And I press the 1 key
    Then the Course Calculator display should be "81"
    When I replace the Course Calculator display with "164" using native text input
    And I press the home key
    And I press the shift right key
    And I press the backspace key
    Then the Course Calculator display should be "64"
    When I press "sqrt" in the Course Calculator block
    Then the Course Calculator display should be "sqrt(64)"
    And the Course Calculator copy data should be "sqrt(64)"
    When I press "=" in the Course Calculator block
    Then the Course Calculator display should be "8"
    And the Course Calculator operation should be "sqrt(64) ="

  Scenario Outline: Scientific continuation shows the round-trip operand after Equals
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "0.3333333333"
    And the Course Calculator copy data should be "0.3333333333"
    When <multiply>
    Then the Course Calculator display should be "0.3333333333333333*"
    And the Course Calculator copy data should be "0.3333333333333333*"
    When I enter "30000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "10000000000"

    Examples:
      | multiply                                             |
      | I enter "*" using the Course Calculator keyboard     |
      | I press "*" in the Course Calculator block           |

  Scenario: Consecutive Scientific Equals keeps the result without repeating an operation
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "0.3333333333"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I enter "*30000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "10000000000"

  Scenario: Scientific memory arithmetic and standalone recall retain a completed result
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    And I press the following buttons in the Course Calculator block:
      | M+ | M+ | M- | C | MR |
    Then the Course Calculator display should be "0.3333333333333333"
    When I enter "*30000000000" using the Course Calculator keyboard
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "10000000000"

  Scenario: Scientific memory inserts a full-precision operand while preserving the insertion caret
    When I type "1.23456789012345" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    And I type "2+4*3" in the Course Calculator block
    And I press the left key
    And I press the left key
    And I press the shift left key
    And I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "2+1.23456789012345*3"
    When I press the backspace key
    Then the Course Calculator display should be "2+1.2345678901234*3"

  Scenario: Scientific memory recall that extends a literal keeps the existing text editing behavior
    When I type "1/3" in the Course Calculator block
    And I press "M+" in the Course Calculator block
    And I type "2" in the Course Calculator block
    And I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "20.3333333333"

  Scenario: Scientific edit and native Undo cannot restore a previous result association
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    And I press the ctrl a key
    And I press the ctrl x key
    Then the Course Calculator display should be ""
    When I press the ctrl z key
    Then the Course Calculator display should be "0.3333333333"
    When I press the end key
    And I enter "*30000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "9999999999"

  Scenario: Scientific selection replacement edits the displayed result without expanding it
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    And I press the shift left key
    And I press "*" in the Course Calculator block
    Then the Course Calculator display should be "0.333333333*"
    When I enter "30000000000" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "9999999990"

  Scenario: Scientific native input can replace a materialized continuation operand
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    And I enter "*30000000000" using the Course Calculator keyboard
    Then the Course Calculator display should be "0.3333333333333333*30000000000"
    When I replace the Course Calculator display with "0.3333333333*30000000000" using native text input
    And I press the enter key
    Then the Course Calculator display should be "9999999999"

  Scenario: Scientific continuation keeps the precedence of a negative result
    When I type "-1/3" in the Course Calculator block
    And I press the enter key
    And I enter "^2" using the Course Calculator keyboard
    Then the Course Calculator display should be "-0.3333333333333333^2"
    When I press the enter key
    Then the Course Calculator display should be "-0.1111111111"

  Scenario Outline: Scientific whole-expression actions use the retained result
    When I type "1/3" in the Course Calculator block
    And I press the enter key
    And I click on "<control>" "css_element"
    Then the Course Calculator display should be "<draft>"
    When I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | control                                                                       | draft                      | result       |
      | .block_course_calculator button[data-action='unary'][data-value='reciprocal'] | 1/(0.3333333333333333)     | 3            |
      | .block_course_calculator button[data-action='unary'][data-value='square']     | (0.3333333333333333)^2     | 0.1111111111 |
      | .block_course_calculator button[data-action='func'][data-value='sin(']        | sin(0.3333333333333333)    | 0.0058177314 |

  Scenario: Scientific percentage consumes the unrounded completed result
    When I type "0.00009999999999" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "0.0001"
    When I press "%" in the Course Calculator block
    Then the Course Calculator display should be "9.999999999E-7"

  Scenario: Scientific factorial validates the materialized value and allows correction
    When I type "1.0000000000000002" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "1"
    When I enter "!" using the Course Calculator keyboard
    Then the Course Calculator display should be "1.0000000000000002!"
    When I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I replace the Course Calculator display with "3!" using native text input
    And I press the enter key
    Then the Course Calculator display should be "6"

  Scenario Outline: Scientific round-trip continuation keeps exponent literals at binary64 boundaries
    When I type "<expression>" in the Course Calculator block
    And I press the enter key
    And I enter "<continuation>" using the Course Calculator keyboard
    Then the Course Calculator display should be "<draft>"
    When I press the enter key
    Then the Course Calculator display should be "1"

    Examples:
      | expression                | continuation               | draft                                            |
      | 1e-323/2                  | /5e-324                    | 5E-324/5E-324                                    |
      | 1.7976931348623157e308*1  | /1.7976931348623157e308    | 1.7976931348623157E+308/1.7976931348623157E308     |
