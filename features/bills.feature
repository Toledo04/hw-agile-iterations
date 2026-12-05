@bills
Feature: Bills page
  So that I can look up bills in Congress,
  I want to search congress.gov for bills from a Bills page.

Background:
  Given congress.gov returns a bill titled "Clean Water Act"

Scenario: The navbar links to the bills page
  Given I am on the homepage
  Then the navbar should have a link to the bills page

Scenario: Opening the bills page shows recent bills
  When I visit the bills page
  Then I should see "Search congress.gov for bills"
  And I should see "Clean Water Act"

Scenario: Searching by congress and bill type
  When I visit the bills page
  And I fill in "Congress" with "119"
  And I select "HR" from "Bill type"
  And I press "Search"
  Then I should see "Clean Water Act"

Scenario: Choosing a bill type without a congress number
  When I visit the bills page
  And I select "HR" from "Bill type"
  And I press "Search"
  Then I should see "Enter a congress number to search by bill type."

Scenario: Search results are shown in a table
  When I visit the bills page
  Then I should see "Showing 1 of 1 bills"
  And I should see "HR 1"
  And I should see "House Bill"
  And I should see "Referred to the House Committee on Energy and Commerce on Jan 3, 2025"

Scenario: Saving a bill shows its saved details
  Given congress.gov provides details and a summary for the bill
  When I visit the bills page
  And I press "Save"
  Then the browser should show the saved bill record
  And I should see "Clean Water Act"
  And I should see "A test bill summary."

Scenario: Saved bills can be found later
  Given congress.gov provides details and a summary for the bill
  When I visit the bills page
  And I press "Save"
  And I follow "Saved bills"
  Then I should see "Clean Water Act"

Scenario: Saved bills appear alongside search results
  Given a bill titled "Saved local bill" is saved
  When I visit the bills page
  Then I should see "Clean Water Act"
  And I should see "Saved local bill"
  When I follow "View"
  Then I should see "Saved local bill"

@a11y
Scenario: The bills page with saved bills is accessible
  Given a bill titled "Saved local bill" is saved
  When I visit the bills page
  Then the page should be axe clean
