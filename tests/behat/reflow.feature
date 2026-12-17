@block @block_course_calculator @javascript @a11y11
Feature: Course Calculator reflows with enlarged text in the block drawer
  In order to use the calculator at a larger text size
  As a learner
  I need its text and controls to stay visible and usable in a narrow drawer

  Scenario Outline: Basic and scientific calculators keep their functions when text is doubled
    Given the Finnish language pack is available locally
    And the following config values are set as admin:
      | theme | boost |
    And the following "courses" exist:
      | fullname          | shortname |
      | Calculator course | CALC101   |
    And the following "users" exist:
      | username | lang       |
      | learner  | <language> |
    And the following "course enrolments" exist:
      | user    | course  | role    |
      | learner | CALC101 | student |
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion | defaultweight | configdata                                                                         |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | 0             |                                                                                    |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | 1             | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
    And I change the viewport size to "<viewport>" without runtime scaling
    When I am on the "Calculator course" course page logged in as learner
    Then the Course Calculator pointer targets should meet WCAG 2.5.8
    And the Course Calculators should fit in the viewport without horizontal scrolling
    When I type "12345678901234" in the Course Calculator block
    And I press "+" in the Course Calculator block
    And I type "98765432109876" in the Course Calculator block
    Then the Course Calculator pending descriptions should be in order:
      | <pending> |
    When I press "=" in the Course Calculator block
    And I set the focus on the ".advanced-calculator[data-mode='scientific'] input" "css_element"
    And I enter "1E-111+2E-112+3E-113+4E-114+5E-115+6E-116+7E-117" using the Course Calculator keyboard
    And I press the enter key
    Then the Course Calculator displays should be in order:
      | 111 111 111 011 110 |
      | 1.234567E-111       |
    When I press the following buttons in the Course Calculator block:
      | C | 2 | / | 0 | = |
    Then I should see "<error>" in the ".advanced-calculator[data-mode='basic'] [data-region='error']" "css_element"
    When I double the rendered text size in the Course Calculators
    Then the Course Calculators should fit in the viewport without horizontal scrolling
    And the Course Calculator pointer targets should meet WCAG 2.5.8
    And the Course Calculator text contrast should meet WCAG AA in basic mode
    And the Course Calculator text contrast should meet WCAG AA in scientific mode
    When I click on ".advanced-calculator[data-mode='scientific'] button[data-value='RAD']" "css_element"
    Then the "aria-pressed" attribute of ".advanced-calculator[data-mode='scientific'] button[data-value='RAD']" "css_element" should contain "true"
    When I set the focus on the ".advanced-calculator[data-mode='basic'] input" "css_element"
    And I press the tab key
    Then the focused element is ".advanced-calculator[data-mode='basic'] button[data-action='history-clear']" "css_element"
    And the Course Calculator keyboard focus contrast should meet WCAG AA in basic mode
    When I press the enter key
    Then "li" "css_element" should not exist in the ".advanced-calculator[data-mode='basic'] [data-region='history']" "css_element"
    And I should see "1.234567E-111" in the ".advanced-calculator[data-mode='scientific'] [data-region='history']" "css_element"
    When I set the focus on the ".advanced-calculator[data-mode='scientific'] input" "css_element"
    And I press the tab key
    Then the focused element is ".advanced-calculator[data-mode='scientific'] button[data-action='history-clear']" "css_element"
    And the Course Calculator keyboard focus contrast should meet WCAG AA in scientific mode
    When I press the enter key
    Then "li" "css_element" should not exist in the ".advanced-calculator[data-mode='scientific'] [data-region='history']" "css_element"
    And the Course Calculators should fit in the viewport without horizontal scrolling

    Examples:
      | language | viewport | pending                       | error                                                                 |
      | en       | 320x1060 | 12 345 678 901 234, Add.       | Division by zero is not allowed. Use a nonzero divisor.               |
      | en       | 375x1060 | 12 345 678 901 234, Add.       | Division by zero is not allowed. Use a nonzero divisor.               |
      | fi       | 320x1060 | 12 345 678 901 234, Yhteenlasku. | Nollalla jakaminen ei ole sallittua. Käytä nollasta poikkeavaa jakajaa. |
      | fi       | 375x1060 | 12 345 678 901 234, Yhteenlasku. | Nollalla jakaminen ei ole sallittua. Käytä nollasta poikkeavaa jakajaa. |
