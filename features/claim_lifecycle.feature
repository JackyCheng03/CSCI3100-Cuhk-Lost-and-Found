Feature: Item claim submission and review lifecycle
  As a CUHK student or facility staff member
  I want to submit, review, and track lost item claims
  So that lost items are returned to their rightful owners

  Background:
    Given an organization "University Library" with code "ULIB" and location "Central Campus" exists
    And a student user "Austin Student" with email "austin@link.cuhk.edu.hk" and password "Password123!" exists
    And a staff user "Library Staff" with email "lib_staff@link.cuhk.edu.hk" and password "SPassword123!" for "University Library" exists
    And an available item "Silver MacBook Air" found at "2/F Library" under "University Library" exists

  Scenario: Student submits a claim and sees it on My Claims
    Given I am logged in as "austin@link.cuhk.edu.hk" with password "Password123!"
    When I visit the item page for "Silver MacBook Air"
    And I fill in "Proof of Ownership" with "Blue dragon sticker on the lid"
    And I fill in "Contact Details (Phone / WhatsApp)" with "98765432"
    And I press "Submit Claim"
    Then I should be on the "My Claims" page
    And I should see "Your claim has been submitted"
    And I should see "Silver MacBook Air"
    And I should see "UNDER REVIEW"

  Scenario: Facility staff approves a pending claim and marks item collected
    Given a pending claim on "Silver MacBook Air" by "austin@link.cuhk.edu.hk" with proof "Blue dragon sticker on the lid" exists
    And I am logged in as "lib_staff@link.cuhk.edu.hk" with password "SPassword123!"
    When I visit the item page for "Silver MacBook Air"
    And I press "Approve Claim"
    Then I should see "Claim by Austin Student approved."
    When I press "Mark as Collected"
    Then I should see "COLLECTED"

  Scenario: Facility staff logs a new found item
    Given I am logged in as "lib_staff@link.cuhk.edu.hk" with password "SPassword123!"
    And I am on the items page
    When I click "Report Found Item"
    And I fill in "Item Title" with "iPad Air"
    And I select "Electronics" from "Category"
    And I fill in "Location Found" with "University Library 4/F"
    And I fill in "Description" with "Space grey iPad Air with Apple Pencil"
    And I press "Log Found Item"
    Then I should see "Found item logged successfully."
    And I should see "iPad Air"
    And I should see "AVAILABLE"