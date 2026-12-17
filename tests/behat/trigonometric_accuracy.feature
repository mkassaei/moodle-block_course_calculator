@block @block_course_calculator @javascript
Feature: Scientific trigonometry preserves represented angles
  In order to trust trigonometric results
  As a learner
  I need periodic degree calculations and explicit tangent pole errors

  Background:
    Given the following "courses" exist:
      | fullname          | shortname |
      | Calculator course | CALC101   |
    And the following "blocks" exist:
      | blockname         | contextlevel | reference | pagetypepattern | defaultregion |
      | course_calculator | Course       | CALC101   | course-view-*   | side-pre      |
    And I am on the "Calculator course" course page logged in as admin
    And the Course Calculator block mode is "scientific"

  Scenario Outline: Degree trigonometry reduces the represented angle before conversion
    When I type "<expression>" in the Course Calculator block
    And I press the enter key
    Then the Course Calculator display should be "<result>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And the Course Calculator polite status should be "Result: <result>"

    Examples:
      | expression                | result           |
      | sin(3600000000000030)     | 0.5              |
      | sin(-3600000000000030)    | -0.5             |
      | sin(3600000000000000.5)   | 0.0087265355     |
      | cos(3600000000000000)     | 1                |
      | sin(360000000000)         | 0                |
      | cos(90)                   | 0                |
      | sin(-180)                 | 0                |
      | sin(270)                  | -1               |
      | tan(360000000000045)      | 1                |
      | tan(-360000000000045)     | -1               |
      | cos(1E308)                | 0.4383711468     |
      | sin(1E-20)                | 1.745329252E-22  |
      | tan(5E-322)               | 1E-323           |

  Scenario Outline: Tangent evaluates numeric inputs on either side of a pole
    When I press "<mode>" in the Course Calculator block
    And I type "<expression>" in the Course Calculator block
    And I press "=" in the Course Calculator block
    Then the Course Calculator display should be approximately "<result>"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"

    Examples:
      | mode | expression                           | result            |
      | DEG  | tan(89.99999999999999)/1E15            | 4.0318320510      |
      | DEG  | tan(90.00000000000001)/1E15            | -4.0318320510     |
      | DEG  | tan(-89.99999999999999)/1E15           | -4.0318320510     |
      | RAD  | tan(1.570796326794896)/1E15            | 1.3748233864      |
      | RAD  | tan(1.5707963267948963)/1E15           | 3.5301143212      |
      | RAD  | tan(1.5707963267948966)/1E15           | 16.3312393532     |
      | RAD  | tan(1.5707963267948968)/1E15           | -6.2184311638     |
      | RAD  | tan(-1.5707963267948968)/1E15          | 6.2184311638      |
      | RAD  | tan(-1.5707963267948963)/1E15          | -3.5301143212     |
      | RAD  | tan(4.712388980384691)/1E15            | -1.4194838930     |

  Scenario Outline: Exact symbolic and degree poles produce a field-linked error
    Given I press "<mode>" in the Course Calculator block
    And I type "<expression>" in the Course Calculator block
    And I record Course Calculator status messages
    When I press the enter key
    Then I should see "Value is outside the valid function range." in the "Course Calculator" "block"
    And the Course Calculator input should be marked invalid with an error message
    And the Course Calculator input should have an accessible name and error description
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |

    Examples:
      | mode | expression               |
      | DEG  | tan(-3600000000000090)   |
      | RAD  | tan(-pi/2)               |
      | RAD  | tan(3*pi/2)              |
      | RAD  | tan(pi/4+pi/4)           |
      | RAD  | tan(3*(pi/6))            |

  Scenario: Finnish radian tangent recovers from a symbolic pole with a finite numeric input
    Given the Finnish language pack is available locally
    And I follow "Preferences" in the user menu
    And I follow "Preferred language"
    And I set the field "Preferred language" to "fi"
    And I press "Save changes"
    And I am on "Calculator course" course homepage
    And I press "RAD" in the Course Calculator block
    And I type "tan(pi/2)" in the Course Calculator block
    And I record Course Calculator status messages
    When I press "=" in the Course Calculator block
    Then I should see "Arvo ei ole funktion määrittelyalueella." in the ".block_course_calculator [role='alert']" "css_element"
    And the Course Calculator input should have an accessible name and error description
    And "li" "css_element" should not exist in the ".block_course_calculator ol[data-region='history']" "css_element"
    And the recorded Course Calculator status messages should be:
      | |
    When I replace the Course Calculator display with "tan(1,5707963267948968)/1E15" using native text input
    And I press the enter key
    Then the Course Calculator display should be "-6.2184311638"
    And the Course Calculator polite status should be "Tulos: -6.2184311638"
    And the "aria-invalid" attribute of ".block_course_calculator [data-region='display']" "css_element" should contain "false"
    And the focused element is ".block_course_calculator [data-region='display']" "css_element"
    And I should see "1" node occurrences of type "li" in the ".block_course_calculator ol[data-region='history']" "css_element"
