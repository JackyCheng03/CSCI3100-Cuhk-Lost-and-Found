Given("the following facilities exist:") do |table|
  table.hashes.each do |row|
    Organization.create!(
      name: row["name"],
      code: row["code"],
      location: row["location"]
    )
  end
end

Given("the following items exist:") do |table|
  table.hashes.each do |row|
    org = Organization.find_by!(name: row["facility"])
    Item.create!(
      title: row["title"],
      description: row["description"],
      category: row["category"],
      location_found: row["location_found"],
      status: row["status"],
      found_on: Date.current,
      organization: org
    )
  end
end

Given("I am on the items page") do
  visit items_path
end

When("I select {string} from {string}") do |option, field|
  select option, from: field
end

When("I click {string}") do |link_text|
  click_link link_text
end

Then("I should not see {string}") do |text|
  expect(page).not_to have_content(text)
end
