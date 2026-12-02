Feature: Cross-facility denial
  Scenario: Staff cannot use another facility's private record
    Given an available item "Blue bottle" at "University Library"
    And a staff member of "Sports Centre"
    When I am logged in as that staff member
    And I open the library item's staff page
    Then access is denied
    When I try to collect the library item
    Then access is denied
    And the item is not collected
