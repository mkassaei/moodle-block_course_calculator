@block @block_course_calculator @javascript @a11y12
Feature: Course Calculator pointer targets meet minimum size or spacing
  In order to use the calculator with a pointer
  As a learner
  I need to activate each control without hitting a neighboring control

  Scenario Outline: Calculator targets meet WCAG 2.5.8 in the block drawer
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
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion | configdata |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      | <config>   |
    And I change the viewport size to "<viewport>" without runtime scaling
    When I am on the "Calculator course" course page logged in as learner
    Then the "data-mode" attribute of ".block_course_calculator .advanced-calculator" "css_element" should contain "<mode>"
    And the Course Calculator pointer targets should meet WCAG 2.5.8
    And I should see "<clear history>" in the ".block_course_calculator button[data-action='history-clear']" "css_element"
    When I press the following buttons in the Course Calculator block:
      | 2 | + | 3 | = |
    Then the Course Calculator history should contain "= 5"
    And the Course Calculator pointer targets should meet WCAG 2.5.8
    When I click on ".block_course_calculator button[data-action='history-clear']" "css_element"
    Then "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | language | viewport  | mode       | clear history         | config                                                                         |
      | en       | 1440x1060 | basic      | Clear history         |                                                                                |
      | en       | 320x1060  | basic      | Clear history         |                                                                                |
      | fi       | 1440x1060 | basic      | Tyhjennä laskuhistoria |                                                                                |
      | fi       | 320x1060  | basic      | Tyhjennä laskuhistoria |                                                                                |
      | en       | 1440x1060 | scientific | Clear history         | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
      | en       | 320x1060  | scientific | Clear history         | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
      | fi       | 1440x1060 | scientific | Tyhjennä laskuhistoria | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
      | fi       | 320x1060  | scientific | Tyhjennä laskuhistoria | Tzo4OiJzdGRDbGFzcyI6MTp7czoxNDoiY2FsY3VsYXRvcm1vZGUiO3M6MTA6InNjaWVudGlmaWMiO30= |
