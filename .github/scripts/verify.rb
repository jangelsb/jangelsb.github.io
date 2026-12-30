require_relative "gumroad"

class Check < Gumroad
  def verify(post)
    request = Net::HTTP::Get.new("https://api.gumroad.com/v2/emails?type=draft".then { |s| URI(s) })
    rows = perform(request).fetch("emails")
    matches = rows.select { |row| row["subject"] == post.fields[:subject] }
    abort "Expected exactly one matching test draft" unless matches.size == 1
    id = URI.encode_www_form_component(matches.first.fetch("id"))
    email = perform(Net::HTTP::Get.new(URI("https://api.gumroad.com/v2/emails/#{id}"))).fetch("email")
    abort "Unexpected state" unless email.fetch("state") == "draft" &&
      email.fetch("scheduled_at").nil? && email.fetch("published_at").nil? &&
      email["recipients_count"].to_i.zero? && email.fetch("message").include?(post.url)
    puts "Verified saved test draft."
  end
end
Check.new(ENV.fetch("GUMROAD_ACCESS_TOKEN")).verify(Newsletter.new("2026-01-01-gumroad-draft-check.md"))
