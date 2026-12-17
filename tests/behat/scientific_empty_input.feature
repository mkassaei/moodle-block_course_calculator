@block @block_course_calculator @javascript
Feature: Scientific operations distinguish an empty draft from zero
  In order to trust the input used for calculations
  As a learner
  I need the calculator to report a missing operand and let me continue editing

  Background:
    Given I log in as "admin"
    And I am on site homepage
    And I turn editing mode on
    And I add the "Course Calculator" block
    And the Course Calculator block mode is "scientific"
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"

  Scenario Outline: An operation that requires an operand rejects an empty result draft
    When I enter "6*7" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "42"
    When I press the ctrl a key
    And I press the ctrl x key
    And I press "<button>" in the Course Calculator block
    Then the Course Calculator display should be ""
    And the Course Calculator copy data should be ""
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Invalid expression." in the "Course Calculator" "block"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | button     |
      | =          |
      | sqrt       |
      | square     |
      | reciprocal |
      | %          |
      | M+         |
      | M-         |

  Scenario: An empty display set without an input event is adopted and remains editable
    When I enter "6*7" using the Course Calculator keyboard
    And I press the enter key
    And the Course Calculator display value changes to "" without an input event
    And I press "sqrt" in the Course Calculator block
    Then the Course Calculator display should be ""
    And the Course Calculator input should be marked invalid with an error message
    When I type "9"
    Then the Course Calculator display should be "9"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "10"
    And the Course Calculator operation should be "9+1 ="

  Scenario: Keyboard percentage rejects whitespace and a function can start from the draft
    When I replace the Course Calculator display with "   " using native text input
    And I type "%"
    Then the Course Calculator input should be marked invalid with an error message
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    When I press "sin" in the Course Calculator block
    Then the Course Calculator display should be "sin("
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I type "30)"
    And I press the enter key
    Then the Course Calculator display should be "0.5"

  Scenario: Empty memory arithmetic leaves the stored value available for recall
    When I type "7"
    And I press "M+" in the Course Calculator block
    And I enter "+35" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "42"
    When I press the ctrl a key
    And I press the ctrl x key
    And I press "M+" in the Course Calculator block
    And I press "M-" in the Course Calculator block
    Then the Course Calculator input should be marked invalid with an error message
    When I press "MR" in the Course Calculator block
    Then the Course Calculator display should be "7"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "8"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Backspace leaves an empty draft and an incomplete minus sign editable
    When I enter "-5" using the Course Calculator keyboard
    And I press the backspace key
    Then the Course Calculator display should be "-"
    When I press the backspace key
    Then the Course Calculator display should be ""
    When I type "%"
    Then the Course Calculator display should be ""
    And the Course Calculator input should be marked invalid with an error message

  Scenario Outline: Explicit zero loses no arithmetic behavior
    When I type "0"
    And I press "<button>" in the Course Calculator block
    Then the Course Calculator display should be "<wrapped>"
    When I press the enter key
    Then the Course Calculator display should be "0"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"

    Examples:
      | button | wrapped |
      | sqrt   | sqrt(0) |
      | square | (0)^2   |
      | %      | 0       |

  Scenario: Reciprocal of explicit zero still reports division by zero
    When I press "reciprocal" in the Course Calculator block
    Then the Course Calculator display should be "1/(0)"
    When I press the enter key
    Then the Course Calculator input should be marked invalid with an error message
    And I should see "Division by zero is not allowed. Use a nonzero divisor." in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario Outline: Clear commands provide zero for the next operation
    When the Course Calculator display value changes to "" without an input event
    And I press "<clear>" in the Course Calculator block
    Then the Course Calculator display should be "0"
    When I press "sqrt" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "0"
    And the Course Calculator operation should be "sqrt(0) ="

    Examples:
      | clear |
      | C     |
      | CE    |

  Scenario: Square root after initialization lets the learner type the argument
    When I click on ".block_course_calculator button[data-action='unary'][data-value='sqrt']" "css_element"
    Then the Course Calculator display should be "sqrt(0)"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    When I enter "81" using the Course Calculator keyboard
    Then the Course Calculator display should be "sqrt(81)"
    When I press the enter key
    Then the Course Calculator display should be "9"

  Scenario: Square root after Clear keeps the caret inside the argument
    When I enter "25" using the Course Calculator keyboard
    And I press "C" in the Course Calculator block
    And I click on ".block_course_calculator button[data-action='unary'][data-value='sqrt']" "css_element"
    And I press the 8 key
    Then the Course Calculator display should be "sqrt(8)"
    When I press the 1 key
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "9"
    And the Course Calculator operation should be "sqrt(81) ="

  Scenario: Activating square root with the keyboard retains button focus
    When I set the focus on the ".block_course_calculator button[data-action='unary'][data-value='sqrt']" "css_element"
    And I press the space key
    Then the Course Calculator display should be "sqrt(0)"
    And the focused element is ".block_course_calculator button[data-action='unary'][data-value='sqrt']" "css_element"

  Scenario Outline: Square and reciprocal let the learner enter the initial operand after activating the control
    When I click on ".block_course_calculator button[data-action='unary'][data-value='<control>']" "css_element"
    Then the Course Calculator display should be "<placeholder>"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    When I enter "81" using the Course Calculator keyboard
    Then the Course Calculator display should be "<expression>"
    When I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | control    | placeholder | expression | result      |
      | square     | (0)^2       | (81)^2     | 6561        |
      | reciprocal | 1/(0)       | 1/(81)     | 0.012345679 |

  Scenario Outline: After Clear, square and reciprocal keep the caret in the replacement operand
    When I enter "25" using the Course Calculator keyboard
    And I press "C" in the Course Calculator block
    And I click on ".block_course_calculator button[data-action='unary'][data-value='<control>']" "css_element"
    And I press the 8 key
    Then the Course Calculator display should be "<firstdigit>"
    When I press the 1 key
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be "<result>"

    Examples:
      | control    | firstdigit | result      |
      | square     | (8)^2      | 6561        |
      | reciprocal | 1/(8)      | 0.012345679 |

  Scenario Outline: Square and reciprocal wrap a previously entered operand
    When I enter "81" using the Course Calculator keyboard
    And I click on ".block_course_calculator button[data-action='unary'][data-value='<control>']" "css_element"
    Then the Course Calculator display should be "<expression>"
    When I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | control    | expression | result      |
      | square     | (81)^2     | 6561        |
      | reciprocal | 1/(81)     | 0.012345679 |

  Scenario Outline: Keyboard activation of square and reciprocal retains button focus
    When I set the focus on the ".block_course_calculator button[data-action='unary'][data-value='<control>']" "css_element"
    And I press the <key> key
    Then the Course Calculator display should be "<placeholder>"
    And the focused element is ".block_course_calculator button[data-action='unary'][data-value='<control>']" "css_element"

    Examples:
      | control    | key   | placeholder |
      | square     | enter | (0)^2       |
      | reciprocal | space | 1/(0)       |

  Scenario: Square of the selected placeholder zero can be evaluated directly
    When I press "square" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "0"
    And the Course Calculator operation should be "(0)^2 ="

  Scenario: Reciprocal continues to reject an explicitly typed zero
    When I press the 0 key
    And I press "reciprocal" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "1/(0)"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Division by zero is not allowed. Use a nonzero divisor." in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
