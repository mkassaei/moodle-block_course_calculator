@block @block_course_calculator @javascript
Feature: Scientific calculator validates number grouping before using an expression
  In order to trust a calculation with grouped numbers
  As a learner
  I need malformed grouping to remain visible and be reported

  Background:
    Given I log in as "admin"
    And I am on site homepage
    And I turn editing mode on
    And I add the "Course Calculator" block
    And the Course Calculator block mode is "scientific"
    And I set the focus on the ".block_course_calculator [data-region='display']" "css_element"

  Scenario Outline: Valid groups and spaces around expression tokens retain their meaning
    When I paste "<expression>" at the cursor in the Course Calculator block
    Then the Course Calculator display should be "<expression>"
    And the Course Calculator copy data should be "<copied>"
    When I press the enter key
    Then the Course Calculator display should be "<result>"

    Examples:
      | expression       | copied      | result      |
      | 1 234            | 1234        | 1 234       |
      | 1 234 567        | 1234567     | 1 234 567   |
      | 1 234 + 5 678    | 1234+5678   | 6 912       |
      | 1 234,56         | 1234,56     | 1 234.56    |
      | 1 234.56         | 1234.56     | 1 234.56    |
      | pow( 2 ; 3 )     | pow(2;3)    | 8           |
      | -1 234 + 2       | -1234+2     | -1 232      |
      | 2e - 1           | 2e-1        | 0.2         |
      | 1 234E-2         | 1234E-2     | 12.34       |

  Scenario Outline: Malformed number grouping remains visible and cannot be evaluated
    When I paste "<expression>" at the cursor in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "<expression>"
    And the Course Calculator copy data should be "<expression>"
    And the Course Calculator input should be marked invalid with an error message
    And I should see "Invalid number." in the "Course Calculator" "block"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | expression       |
      | 1 2              |
      | 12 34            |
      | 1 23 456         |
      | 1234 567         |
      | 2 + 1 2 * 3      |
      | 1.2 345          |
      | 1E-1 234         |

  Scenario: Typing a space followed by digits preserves the grouping draft
    When I type "1 2"
    And I press the enter key
    Then the Course Calculator display should be "1 2"
    And the Course Calculator input should be marked invalid with an error message
    When I type "34"
    Then the Course Calculator display should be "1 234"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    When I press the enter key
    Then the Course Calculator operation should be "1 234 ="

  Scenario: Native Cut and Redo preserve an invalid grouping left by editing a formatted result
    When I type "12345"
    And I press the enter key
    Then the Course Calculator display should be "12 345"
    When I press the shift left key
    And I press the ctrl x key
    And I press the enter key
    Then the Course Calculator display should be "12 34"
    And the Course Calculator input should be marked invalid with an error message
    When I press the ctrl z key
    Then the Course Calculator display should be "12 345"
    When I press the ctrl y key
    Then the Course Calculator display should be "12 34"
    When I press the end key
    And I press the 5 key
    And I press the enter key
    Then the Course Calculator display should be "12 345"
    And I should see "2" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Assigning malformed grouping directly to the display cannot affect memory or percentage
    When I type "7"
    And I press "M+" in the Course Calculator block
    And the Course Calculator display value changes to "1 2" without an input event
    And I press "M+" in the Course Calculator block
    Then the Course Calculator input should be marked invalid with an error message
    When I press "M-" in the Course Calculator block
    And I press "%" in the Course Calculator block
    Then the Course Calculator display should be "1 2"
    And the Course Calculator input should be marked invalid with an error message
    When I press the following buttons in the Course Calculator block:
      | C | MR |
    Then the Course Calculator display should be "7"

  Scenario: A function containing malformed grouping cannot produce a result
    When I replace the Course Calculator display with "1 2" using native text input
    And I press "sqrt" in the Course Calculator block
    Then the Course Calculator display should be "sqrt(1 2)"
    When I press "=" in the Course Calculator block
    Then the Course Calculator input should be marked invalid with an error message
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

  Scenario: Managed Backspace continues to skip a generated grouping separator
    When I type "12345"
    And I press the enter key
    Then the Course Calculator display should be "12 345"
    When I press the backspace key
    Then the Course Calculator display should be "1 234"
    When I enter "+1" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator display should be "1 235"
