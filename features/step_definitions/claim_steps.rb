Given('an organization {string} with code {string} and location {string} exists') do |name, code, location|
  @organizations ||= {}
  @organizations[name] = Organization.find_or_create_by!(code: code) do |org|
    org.name = name
    org.location = location
  end
end

Given('a student user {string} with email {string} and password {string} exists') do |name, email, password|
  User.find_or_create_by!(email: email) do |u|
    u.name = name
    u.password = password
    u.password_confirmation = password
    u.role = "student"
  end
end

Given('a staff user {string} with email {string} and password {string} for {string} exists') do |name, email, password, org_name|
  org = @organizations[org_name] || Organization.find_by!(name: org_name)
  User.find_or_create_by!(email: email) do |u|
    u.name = name
    u.password = password
    u.password_confirmation = password
    u.role = "staff"
    u.organization = org
  end
end

Given('an available item {string} found at {string} under {string} exists') do |title, location_found, org_name|
  org = @organizations[org_name] || Organization.find_by!(name: org_name)
  @items ||= {}
  @items[title] = Item.create!(
    title: title,
    description: "Found item in #{location_found}",
    category: "electronics",
    location_found: location_found,
    found_on: Date.today,
    status: "available",
    organization: org
  )
end

Given('a pending claim on {string} by {string} with proof {string} exists') do |title, email, proof|
  item = @items[title] || Item.find_by!(title: title)
  user = User.find_by!(email: email)
  Claim.create!(
    item: item,
    user: user,
    proof_description: proof,
    contact_details: "98765432",
    status: "pending"
  )
  item.update!(status: "claim_pending")
end

Given('I am logged in as {string} with password {string}') do |email, password|
  visit login_path
  find('input[type="email"], input[name*="email"]').set(email)
  find('input[type="password"], input[name*="password"]').set(password)
  click_button "Sign In"
end

When('I visit the item page for {string}') do |title|
  item = @items[title] || Item.find_by!(title: title)
  visit item_path(item)
end

Then('I should be on the {string} page') do |page_name|
  case page_name
  when "My Claims"
    expect(current_path).to eq(my_claims_path)
  else
    raise "Unknown page: #{page_name}"
  end
end

When('I fill in {string} with {string}') do |field, value|
  fill_in field, with: value
end

When('I press {string}') do |button_text|
  click_button button_text
end

Then('I should see {string}') do |text|
  expect(page).to have_content(text)
end
