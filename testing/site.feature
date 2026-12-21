Feature: The PDF toolkit answers, offers its tools, and joins two files
  As the owner of the PDF toolkit
  I want its tools list, a merge and its API to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # This edition has no accounts: the app is opened without signing in. The PDF files are the step pack's own
  # (found in node_modules/@webship-js/stirling-pdf-steps/tests/assets/ when the project has none of that name).

  @critical
  Scenario: The app answers with its tools
    Given I am on the PDF tools
    Then the tools list should offer "Merge"
    And the "Merge" tool should be available

  Scenario: The server serves
    Then the server should report the status "UP"
    And the server should offer the operation "merge-pdfs"

  Scenario: Two files join into one
    Given I am on the PDF tools
    When I choose the "Merge" tool
    And I add the PDF files "three-pages.pdf, one-page.pdf"
    And I run the tool
    And I download the result
    Then the downloaded PDF should have 4 pages
