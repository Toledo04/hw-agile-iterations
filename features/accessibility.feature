Feature: Accessibility
    So that all users can use our app, and we do not get sued,
    all pages should meet full accessibility standards.

# Accessibility Testing Relies on a Gem Called 'axe'
# axe uses JavaScript to audit pages for compliance with web standards.
# See https://github.com/dequelabs/axe-core-gems/blob/develop/packages/axe-core-cucumber/README.md

## These tests are excluded by default when running cucumber (see config/cucumber.yml)
#  Run cucumber -p a11y to run the 'a11y' profile

@a11y
Scenario: The Homepage
    Given I am on the homepage
    Then the page should be axe clean

@a11y
Scenario: The Login Page
    Given I am on the login page
    # e.g. enable steps like this for debugging.
    # Then show me the page
    Then the page should be axe clean

@a11y
Scenario: The Representatives Page
    Given I am on the representatives page
    Then the page should be axe clean

## CHIPS 10.5 -- add iteration 1/2 additional pages here.
## You may want to set up conditions like searching for data, etc.

## CS169: Add the first page here.
# Be sure to tag the Scenario with @a11y
# @a11y
# Scenario: ...

## CS169: Add the second page here.
# @a11y
# Scenario: ...

## CS169: Add the third page here.
# @a11y
# Scenario: ...

## CS169: Add the fourth page here.
# @a11y
# Scenario: ...

@a11y
Scenario: A State Map Page
    Given I am on the state page for "CA"
    Then I should see "California"
    And the page should be axe clean

@a11y
Scenario: A County Page
    Given I am on the state page for "CA"
    When I click the county with FIPS Code "001"
    Then I should see "Alameda County"
    And the page should be axe clean


@a11y
Scenario: The New News Article Form
    Given I can add news articles without logging in
    And the representative "Barbara Lee" exists
    When I open the new news article form for "Barbara Lee"
    Then I should see "Title"
    And the page should be axe clean

@a11y
Scenario: Bills page search results
    Given congress.gov returns a bill titled "Clean Water Act"
    When I visit the bills page
    And I fill in "Congress" with "119"
    And I select "HR" from "Bill type"
    And I press "Search"
    Then I should see "Clean Water Act"
    And the page should be axe clean

@a11y
Scenario: A saved bill page
    Given congress.gov returns a bill titled "Clean Water Act"
    And congress.gov provides details and a summary for the bill
    When I visit the bills page
    And I press "Save"
    Then I should see "A test bill summary."
    And the page should be axe clean

@a11y
Scenario: The saved bills page
    Given congress.gov returns a bill titled "Clean Water Act"
    And congress.gov provides details and a summary for the bill
    When I visit the bills page
    And I press "Save"
    And I follow "Saved bills"
    Then I should see "Clean Water Act"
    And the page should be axe clean
