Feature: Search and filter lost and found items
  As a CUHK student or staff member
  I want to search and filter items by keyword, facility, category, and status
  So that I can quickly find relevant lost items

  Background:
    Given the following facilities exist:
      | name               | code | location       |
      | University Library | LIB  | Main Campus    |
      | Science Centre     | SC   | Central Campus |
    And the following items exist:
      | title          | description               | category    | location_found         | status        | facility           |
      | AirPods Pro    | White charging case       | electronics | University Library 2/F | available     | University Library |
      | Blue Hoodie    | Navy CUHK zip hoodie      | clothing    | Science Centre LT1     | claim_pending | Science Centre     |
      | Black Umbrella | Foldable compact umbrella | other       | University Library 1/F | collected     | University Library |

  Scenario: Search items by keyword
    Given I am on the items page
    When I fill in "Keyword Search" with "AirPods"
    And I press "Filter"
    Then I should see "AirPods Pro"
    And I should not see "Blue Hoodie"

  Scenario: Filter items by facility, category, and status
    Given I am on the items page
    When I select "Science Centre" from "Facility"
    And I select "Clothing" from "Category"
    And I select "Claim Pending" from "Status"
    And I press "Filter"
    Then I should see "Blue Hoodie"
    And I should not see "AirPods Pro"
    And I should not see "Black Umbrella"