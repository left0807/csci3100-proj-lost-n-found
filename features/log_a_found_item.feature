Feature: Log a found item
  Scenario: Staff log an item and the public page hides private details
    Given a staff member of "University Library"
    And I am logged in as that staff member
    When I log a found item named "Chan Tai Man" with student ID "1155236419"
    Then the public page shows "Black wallet"
    And the public page shows "Wallet"
    And the public page shows "University Library"
    And the public page shows "Learning Garden"
    And the public page shows "22.419"
    And the public page shows "114.207"
    And the public page shows "available"
    And the public page shows "C T M"
    And the public page shows "11******19"
    And the public page hides "Chan Tai Man"
    And the public page hides "1155236419"
    And the public page hides "Cage A"
    And the public page hides "Call extension 1234"
    And the picture does not show the full name or student ID
