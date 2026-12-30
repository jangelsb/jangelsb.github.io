# frozen_string_literal: true

require "cgi"
require "date"
require "json"
require "net/http"
require "yaml"

class Newsletter
  def initialize(filename)
    match = /\A(\d{4}-\d{2}-\d{2})-([a-z0-9]+(?:-[a-z0-9]+)*)\.md\z/.match(filename)
    raise "Expected YYYY-MM-DD-slug.md inside _posts" unless match

    path = File.join("_posts", filename)
    raise "Post must be a regular file" unless File.file?(path) && !File.symlink?(path)

    front_matter = File.read(path)[/\A---\r?\n(.*?)^---\s*$/m, 1]
    raise "Missing post front matter" unless front_matter

    @post = YAML.safe_load(front_matter, permitted_classes: [Date, Time]) || {}
    @date = Date.iso8601(match[1])
    @url = "https://jangelsb.dev/blog/#{match[2]}/"
  end

  attr_reader :url

  def enabled?
    @post["newsletter"] == true && @post["published"] != false
  end

  def fields
    raise "Future post: run manually after publication" if @date > Time.now.utc.to_date
    raise "Use the default post URL" if @post.key?("permalink") || @post.key?("slug")

    subject = @post.fetch("email_subject") { @post.fetch("title") }
    intro = @post.fetch("email_intro") { @post.fetch("description") }
    raise "Provide a single-line subject" unless subject.is_a?(String) && !subject.strip.empty? && !subject.match?(/[\r\n]/)
    raise "Provide an email intro or description" unless intro.is_a?(String) && !intro.strip.empty?

    body = <<~HTML
      <p>#{CGI.escapeHTML(intro)}</p>
      <p><a href="#{url}">Read the full post</a></p>
      <p>Josh</p>
    HTML
    audience = @post.fetch("audience", "followers")
    case audience
    when "followers", "customers"
      target = { audience: audience }
    when "mds"
      target = { audience: "product", link_id: "liknbj" }
    else
      raise "Choose followers, customers or mds for audience"
    end

    target.merge(subject: subject, body: body, draft: "true")
  end
end

class Gumroad
  ENDPOINT = URI("https://api.gumroad.com/v2/emails")

  def initialize(token)
    raise "Set the GUMROAD_ACCESS_TOKEN Actions secret" if token.to_s.empty?

    @token = token
  end

  def create(newsletter)
    fields = newsletter.fields
    if existing?(newsletter.url)
      puts "Already in Gumroad. Leaving existing email untouched."
      return
    end

    request = Net::HTTP::Post.new(ENDPOINT)
    request.set_form_data(fields)
    email = perform(request).fetch("email")
    unless email["state"] == "draft" && !email["published_at"] && !email["scheduled_at"]
      raise "Unexpected email state. Check Gumroad before retrying."
    end
    puts "Draft created. Review it in Gumroad Emails."
  end

  private

  # Check all states so editing a post never overwrites a reviewed email.
  def existing?(url)
    %w[draft scheduled published].any? do |state|
      params = { type: state }
      loop do
        uri = ENDPOINT.dup
        uri.query = URI.encode_www_form(params)
        result = perform(Net::HTTP::Get.new(uri))
        break true if result.fetch("emails").any? { |email| email.fetch("message").to_s.include?(url) }
        break false unless result["next_page_key"]

        params[:page_key] = result["next_page_key"]
      end
    end
  end

  def perform(request)
    request["Authorization"] = "Bearer #{@token}"
    response = Net::HTTP.start(ENDPOINT.host, 443, use_ssl: true, open_timeout: 10, read_timeout: 20) do |http|
      http.request(request)
    end
    # Keep API responses, which can contain private email content, out of CI logs.
    raise "Gumroad returned HTTP #{response.code}. Check token permissions and draft settings." unless response.is_a?(Net::HTTPSuccess)

    result = JSON.parse(response.body)
    raise "Gumroad rejected the request" unless result["success"] == true

    result
  rescue JSON::ParserError
    raise "Invalid Gumroad response. Check existing drafts before retrying."
  end
end

def changed_posts
  return [ENV["POST_FILE"]] unless ENV["POST_FILE"].to_s.empty?

  before = ENV.fetch("BEFORE")
  raise "Use a manual run for an initial push" unless before.match?(/\A[0-9a-f]{40}\z/) && before != "0" * 40

  files = IO.popen(["git", "diff", "--name-only", "-z", "--diff-filter=AMR", before, "HEAD", "--", "_posts/"], &:read)
  raise "Unable to determine changed posts" unless $?.success?

  files.split("\0").grep(/\.md\z/).map { |path| path.delete_prefix("_posts/") }
end

if $PROGRAM_NAME == __FILE__
  create = ARGV == ["--create-drafts"]
  abort "Usage: ruby #{$PROGRAM_NAME} POST_FILENAME.md" unless create || ARGV.size == 1
  (create ? changed_posts : ARGV).each do |filename|
    post = Newsletter.new(filename)
    unless post.enabled?
      puts "Skipping post without newsletter: true or marked unpublished."
      next
    end

    puts post.url
    if create
      Gumroad.new(ENV["GUMROAD_ACCESS_TOKEN"]).create(post)
    else
      puts JSON.pretty_generate(post.fields)
    end
  end
end
