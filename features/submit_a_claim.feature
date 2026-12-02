Feature: Submit a claim
  Scenario: A logged-in user searches and claims an item
    Given an available item "Blue water bottle" at "University Library"
    And a student "student@demo.test"
    When I search for "Blue water bottle"
    Then the public page shows "Blue water bottle"
    When I log in as "student@demo.test"
    And I claim it with email "owner@demo.test" and student ID "1155000099" and evidence "My name is inside the cap"
    Then the item is "claim pending"
    And the claim stores "owner@demo.test" and "1155000099"
    And the public page hides "owner@demo.test"
    And the public page hides "1155000099"
