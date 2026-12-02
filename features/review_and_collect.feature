Feature: Review and collect
  Scenario: Staff approve one claim and record collection
    Given an item with two claims at "University Library"
    When I log in as the library staff
    And I approve the first claim
    And I mark the item collected
    Then the second claim is unsuccessful
    And staff were notified of the further claim
    And a further claim is rejected
