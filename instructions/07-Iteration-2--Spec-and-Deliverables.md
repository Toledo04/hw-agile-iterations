# Iteration 2: Spec and Deliverables

# Iteration 2: Choose a feature that uses an external API

In the following parts, ensure you are writing tests and bringing coverage for ActionMap to **at least 75%** (across the `app/` directory).

## Iteration 2, Part 1—Add an Issues column to News Articles

The Representatives table is currently associated with many news articles. What we’d like you to do in this section is add a new `"Issue"` column to News Articles to make it more specific.

**TASK 2.1**: Add an Issues attribute to news articles. An article's issue can be selected when the article is created.

For a news article, add an ‘Issue’ column to News Articles to relate an article with a particular issue.

This field should be populated by a dropdown on the ‘Create News Article’ page, to associate an issue with a particular article. It should be drawn from the following list:

```
["Free Speech", "Immigration", "Terrorism", "Social Security and
Medicare", "Abortion", "Student Loans", "Gun Control", "Unemployment",
"Climate Change", "Homelessness", "Racism", "Tax Reform", "Net
Neutrality", "Religious Freedom", "Border Security", "Minimum Wage",
"Equal Pay"]
```

## Iteration 2, Part 2

This part of the project comes with a choice: whether you’d like to augment the Representatives portion of the app, or the News Articles portion. In either case, you'll be selecting an external API to use.

Secrets management will play an important role here (similar to how we set up the Geocodio API), whichever option you end up choosing, as will stubbing out and testing external APIs. Refer to the earlier Representatives section for a resource on stubbing out the internet.

### Option 1: News API

Your first option for this task is to use the News API to pre-populate a list of news articles that the user can choose from to rate for a particular representative.  News API is a site that provides a "front end" API to various news sources on the Web.

Sign up for a free key at [newsapi.org](https://newsapi.org/register) and save it in your app as `NEWS_API_KEY`. (Review the credentials section of Iteration 0.) The endpoint you most likely want is [Everything](https://newsapi.org/docs/endpoints/everything).

> **⚠️ Changes in Fall 2026**
>
> **The free News API key only works on `localhost`.** News API's free Developer plan is for development only: its [terms](https://newsapi.org/pricing) do not allow it on a staging or production server, and it rejects requests made from a browser on any other site. It also allows only 100 requests a day, and articles show up 24 hours late. So:
>
> * Call the News API from Rails (a controller or model), never from browser JavaScript. That keeps your key out of the page, too.
> * **In your video, you may run the whole demo on `localhost`.** Say so at the start. Your app must still be deployed, and you still submit its URL: we check Iteration 1 and login on the deployed app ourselves.
> * On the deployed app, the search should fail gracefully: a flash message saying news search is unavailable, not a 500 error page.
> * Stub the News API in every test, so that your test suite and CI do not use up your 100 daily requests. In practice, CI is the main reason teams run out.
>
> If you want the feature to work on the deployed app, use the **Currents API** instead (below, extra credit).

* **TASK 2.2**: Currently, the new news article page (`/representatives/[id]/my_news_item/new`) has fields for Title, Link, Description, Representative, and Issue. Split this into two pages, where a user can first select the Representative and Issue they desire, and click `Search`.
* **TASK 2.3**: This should take them to a second page, where there is a list of the top 5 articles returned from the News API, and they can select one via **radio button**. This list of articles comes from making a query to the News API, and getting the top 5 titles, URLs, and descriptions.
* **TASK 2.4**: A user should be able to select a radio button for their desired article, rate it, and hit the `Save` button to add it to the database.
* **TASK 2.5**: See below for a lo-fi mockup. Text in `blue` is user input, and in `red` are notes.

![](img/news_item_render.jpg)

#### Alternate (extra credit): use the Currents API on the deployed app

Teams choosing Option 1 may use the [Currents API](https://currentsapi.services/en) instead of the News API. Tasks 2.2-2.5 are the same, with Currents as the source of the articles. Its free plan allows 250 requests a day and up to 20 results per request, searches the last 30 days, and **may be used on a deployed app**, as long as you credit Currents and link to the original article. (The `Link` you save with each news item does this; also add a short "Articles from Currents" note on your results page.) Because the feature then works on the deployed app, it is worth **up to 3 points of extra credit** on the Iteration 2 video and links submission (see [Overview and Grading](02-Overview-and-Grading.md)).

To get started:

1. Sign up for a free key at [currentsapi.services](https://currentsapi.services/en/register) and save it in your app as `CURRENTS_API_KEY`, both in your credentials and on your deployed app. (Review the credentials section of Iteration 0.)
2. Read `app/lib/currents.rb`. It is the start of a small wrapper for the [search endpoint](https://currentsapi.services/en/docs/search). The key is sent as an `Authorization: Bearer ...` header, and `Currents::Client` is autoloaded like the congress.gov wrapper:

    ```rb
    client = Currents::Client.from_credentials   # reads CURRENTS_API_KEY
    client.search(keywords: 'Padilla immigration', limit: 5)
    ```

3. Finish `Currents::Client#search`; the `TODO` in the file lists what is missing. Right now it returns the raw hashes from the JSON and ignores errors. It should return `Currents::Article` objects, and raise `Currents::Error` when the key is rejected (401), the daily limit is reached (429), or Currents cannot be reached.
4. Finish `spec/lib/currents/client_spec.rb`. It already shows how to stub Currents with [WebMock](https://github.com/bblimke/webmock), so no test calls the real API; add the examples its `TODO` lists.
5. Build Tasks 2.2-2.5 on top of the client. In the controller, rescue `Currents::Error` and redirect back to the first page with a flash message.

A few things to know about Currents:

* When `keywords` has several words, it only returns articles that contain **all** of them. `"Alex Padilla Immigration"` may find nothing when `"Padilla immigration"` finds plenty. Decide what your search sends, and show a "no articles found" message when the list is empty.
* The free plan returns a short description (about 300 characters), not the full article. That is all Task 2.3 needs.
* At 250 requests a day, the same advice applies as for the News API: stub it in every test.

You may build the News API version first and switch to Currents afterwards. Only the client and the API key change; your controller, views, and tests of the two-page flow should not need to.

### Option 2: Congress.gov API

In this task you will explore adding an functionality to search congress.gov for various bills. Take a look at [api.congress.gov](https://api.congress.gov) and `app/lib/congress.rb`. There is a [very helpful GitHub repository](https://github.com/LibraryOfCongress/api.congress.gov/blob/main/Documentation/BillEndpoint.md) for the API.


Before you begin, you'll need to sign up for an API key. Save the credentials in your app as `CONGRESS_GOV_API_KEY`. (Review the credentials section of Iteration 0.)

* **TASK 2.2**: Scaffold a model, view, and controller for a `bill`. A bill should have the following attributes:
  * `title` (a string)
  * `congress` (an integer, currently 119)
  * `number` (an integer)
  * `original_chamber` (house or senate)
  * `type` (text, see the API documentation for the available bill types)
  * `summary` (text)
  * Consider using `rails generate`'s built-in tools to help speed up this process.
* **TASK 2.3**: The base route should be `/bills` and you should add a link to the navbar called "Bills" which takes the user to the bills index page.
* **TASK 2.4**: The bills index page should allow a user to search the congress.gov API for bills. A user should be able to search based on `congress`, and `bill type`.
  * If a user provides no search parameters, the search should return the **50 most recent bills**.
  * If a user wants to search by bill type, they will be required to provide the congress session number. The user should be able to select from a dropdown of valid types. (See the API documentation for the available bill types)
* **TASK 2.5**: Display the search results as a table.
  * Outside the table show the number of results shown and the total number of results returned by the API.
  * The columns should be: "#", title, congress, type, Chamber, and "Last Action"
  * Format the "#" number column such that the number and chamber are displayed as "HR 123" or "SR 999", where the first text is a shorthand version of the bill type.
  * Format the "Last Action" column such that it has the text of the last action followed by "on Mon, dd, YYYY", e.g. `Became Public Law No: 117-108 on Apr 6, 2022`
  * Add a last column with a button called "Save"
* **TASK 2.6**: Save the bill with a summary.
  * Add a button to save the bill to the database.
  * When saving a bill to the database, you should also extract the bill summary from the congress.gov API.
  * A successful save should redirect the user to the "show" page for that given bill.
  * The show page should display all the info you've saved, but the design is up to you.

### Getting Started with the API

We have provided a very simple wrapper for the congress.gov API inside `app/lib/congress.rb`.
To get started using the API we need to do a few things:

* The wrapper lives under `app/`, so Rails autoloads it. `Congress::Client` is available anywhere in the
  app (including `rails console`) with no `require` needed.
* The gems it needs (`faraday`, `faraday-follow_redirects`, `json`) are already in the Gemfile.
* Call and test the API. Note that paths are relative to the API's base URL, so they do **not**
  start with a `/`:

```rb
API_KEY = ENV.fetch("CONGRESS_GOV_API_KEY", Rails.application.credentials.congress_gov_api_key)
client = Congress::Client.new(API_KEY)
client.get('bill')
client.get('bill', { limit: 100 })

# The wrapper also has helpers for the endpoints you'll need, e.g.:
client.bills(congress: 119).get
client.bills(congress: 119, type: 'hr').get
```

The API we've provided returns JSON results, but it's by no means complete. Feel free to adapt the file as needed.

## Iteration 2, Part 3—Improve Accessibility Testing

 Add accessibility tests for at least two different routes, or two substantially different views of the same route. For this iteration, these should be routes that you have added modified during part of this iteration.


1. Open `features/accessibility.feature` and add scenarios for **two** critical user paths. For example:

```cucumber
Scenario: State map page is accessible
  Given I am on the state map page for "CA"
  Then the page should be axe clean
```

When we run the step `Then the page should be axe clean`, we audit the HTML of whatever is currently in view in the browser, so consider which state of each page (e.g. a table expanded or hidden) you are testing. (These tests will also help contribute to your overall test coverage.)

2. Run the accessibility tests:
```bash
bundle exec cucumber -p a11y
```

3. Fix any violations reported by axe. Common issues include:
  - Missing form labels
  - Images without alt text
  - Insufficient color contrast
  - Missing page landmarks

### Additional Resources and References

If you'd like to more easily test accessibility during development, consider using the following tools and references:

- [axe DevTools Chrome Extension](https://chromewebstore.google.com/detail/axe-devtools-web-accessib/lhdoppojpmngadmnindnejefpokejbdd) - This will run the same axe accessibility tests directly in your browser, and you can use it while developing. Simply install the extension, open the DevTools panel, and select the "axe DevTools" tab.
- [WebAIM Guidelines](https://webaim.org/) - Comprehensive accessibility documentation
- [WCAG 2.2 Quick Reference](https://www.w3.org/WAI/WCAG22/quickref/) - A quick reference for the Web Content Accessibility Guidelines (WCAG) 2.2 standards.
- [ARIA Authoring Practices Guide](https://www.w3.org/WAI/ARIA/apg/) - Guidelines for using ARIA to enhance web accessibility. You might not need this now, but it's a great resource for future projects.

Same as before, but add _at least_ 2 cucumber scenarious for your features built in this part. Any cucumber scenarios you add here will contribute to your overall test coverage.

## Looking ahead to Iteration 3

Whichever option your team picks, Iteration 3 builds on it: Option 1 teams add ratings to news articles, Option 2 teams link bills to the representatives who sponsor them. Keep that in mind when you design your models and views now, and see the next page once Iteration 2 is delivered.

## Iteration 2 Deliverables

Congratulations on completing Iteration 2! The deliverables are the same four as in Iteration 1 (see [Overview and Grading](02-Overview-and-Grading.md)); check your course's calendar for the due dates.

---

[← Iteration 1: Spec and Deliverables](06-Iteration-1--Spec-and-Deliverables.md) | [Contents](README.md) | [Iteration 3: Spec and Deliverables →](08-Iteration-3--Spec-and-Deliverables.md)
