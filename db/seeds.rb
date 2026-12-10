puts "Seeding CUHK facilities..."

library = Organization.find_or_create_by!(code: "ULIB") do |org|
  org.name = "University Library"
  org.location = "Central Campus"
end

sports_centre = Organization.find_or_create_by!(code: "USC") do |org|
  org.name = "University Sports Centre"
  org.location = "Near University Station"
end

college = Organization.find_or_create_by!(code: "LWS") do |org|
  org.name = "Lee Woo Sing College"
  org.location = "Upper Campus"
end

puts "Seeding demo users..."

# Demo Student
student = User.find_or_create_by!(email: "austin@link.cuhk.edu.hk") do |u|
  u.name = "Austin Wong"
  u.password = "Password123!"
  u.role = "student"
  u.organization = nil
end

# Second Student for competing claims
student2 = User.find_or_create_by!(email: "alex@link.cuhk.edu.hk") do |u|
  u.name = "Alex Leung"
  u.password = "Password123!"
  u.role = "student"
  u.organization = nil
end

# Library Staff
lib_staff = User.find_or_create_by!(email: "lib_staff@link.cuhk.edu.hk") do |u|
  u.name = "Library Staff"
  u.password = "SPassword123!"
  u.role = "staff"
  u.organization = library
end

# Sports Centre Staff
sports_staff = User.find_or_create_by!(email: "sports_staff@link.cuhk.edu.hk") do |u|
  u.name = "Sports Centre Staff"
  u.password = "SPassword123!"
  u.role = "staff"
  u.organization = sports_centre
end

# College Staff
lws_staff = User.find_or_create_by!(email: "lws_staff@link.cuhk.edu.hk") do |u|
  u.name = "Lee Woo Sing College Staff"
  u.password = "SPassword123!"
  u.role = "staff"
  u.organization = college
end

puts "Seeding sample items and claims..."

# 1. Available Item (Ready for claims)
umbrella = Item.find_or_create_by!(
  title: "Black Foldable Umbrella",
  organization: library
) do |item|
  item.user = lib_staff
  item.category = "other"
  item.location_found = "G/F near entrance"
  item.description = "Black compact umbrella left on the umbrella rack."
  item.status = "available"
  item.found_on = Date.today - 2
end

# 2. Claim Pending Item (Has an active claim awaiting review)
calc = Item.find_or_create_by!(
  title: "Casio fx-50FH Super FX PLUS Calculator",
  organization: library
) do |item|
  item.user = lib_staff
  item.category = "electronics"
  item.location_found = "LG/F Study Area"
  item.description = "Scientific calculator with official HKEAA approval stamp on it."
  item.status = "claim_pending"
  item.found_on = Date.today - 3
end

Claim.find_or_create_by!(item: calc, user: student) do |claim|
  claim.proof_description = "There is a name label stuck on the sliding cover with my initials and student ID."
  claim.contact_details = "51234567"
  claim.status = "pending"
end

# 3. Collected Item (Approved claim and already picked up)
bottle = Item.find_or_create_by!(
  title: "Blue Stainless Steel Water Bottle",
  organization: sports_centre
) do |item|
  item.user = sports_staff
  item.category = "other"
  item.location_found = "Badminton Court 2 Bench"
  item.description = "500ml metallic blue vacuum insulated bottle."
  item.status = "available"
  item.found_on = Date.today - 7
end

collected_claim = Claim.find_or_create_by!(item: bottle, user: student2) do |claim|
  claim.proof_description = "Minor dent on bottom rim and a sticker on the cap."
  claim.contact_details = "98765432"
  claim.status = "pending"
end

# 4. Available Item (Clothing — Lee Woo Sing College)
jacket = Item.find_or_create_by!(
  title: "White Windbreaker Jacket",
  organization: college
) do |item|
  item.user = lws_staff
  item.category = "clothing"
  item.location_found = "G/F Common Room"
  item.description = "Lightweight white zip-up windbreaker jacket left on a chair."
  item.status = "available"
  item.found_on = Date.today - 1
end

# 5. Available Item (Other — Lee Woo Sing College Canteen, belongs to Alex)
student_card = Item.find_or_create_by!(
  title: "CUHK WS Access+ Card",
  organization: college
) do |item|
  item.user = lws_staff
  item.category = "other"
  item.location_found = "LG2 Canteen"
  item.description = "CUHK WS Access+ Card found near the canteen tray return counter. Owner name and SID held for verification."
  item.status = "available"
  item.found_on = Date.today - 1
end

# Transition through the model lifecycle to verify it works
if bottle.available? || bottle.claim_pending?
  collected_claim.approve!
  bottle.mark_collected!
end

puts "Database seeding complete!"
