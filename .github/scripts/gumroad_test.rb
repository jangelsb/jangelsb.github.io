require "minitest/autorun"
require "tmpdir"
require_relative "gumroad"

class NewsletterTest < Minitest::Test
  def post(options = {})
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir("_posts")
        name = "2026-01-01-switch-macs.md"
        data = { "title" => "Switch Macs", "description" => "Work & <home>" }.merge(options)
        File.write("_posts/#{name}", YAML.dump(data) + "---\n\nBody")
        Newsletter.new(name)
      end
    end
  end

  def test_opt_in
    refute post.enabled?
    refute post("newsletter" => "true").enabled?
    refute post("newsletter" => true, "published" => false).enabled?
    assert post("newsletter" => true).enabled?
    assert_raises(RuntimeError) { Newsletter.new("../secret.md") }
  end

  def test_audience_defaults_and_overrides
    assert_equal "all", post.fields[:audience]
    %w[all followers customers].each do |audience|
      assert_equal audience, post("audience" => audience).fields[:audience]
    end
  end

  def test_template_and_offline_preview
    sample = post("email_subject" => "A & B", "email_cta" => "See <demo>",
                  "email_highlights" => ["Fast & easy", "<script>"])
    body = sample.fields[:body]
    assert_includes body, "<li>Fast &amp; easy</li>"
    assert_includes body, "&lt;script&gt;"
    assert_includes body, "See &lt;demo&gt;"
    assert_includes sample.preview, body
    assert_includes sample.preview, "A &amp; B"
    refute_includes post.fields[:body], "<ul>"
    assert_raises(RuntimeError) { post("email_highlights" => "oops").fields }
  end

  def test_product_and_overrides
    fields = post("audience" => "mds", "email_subject" => "New", "email_intro" => "Hello").fields
    assert_equal "New", fields[:subject]
    assert_includes fields[:body], "Hello"
    assert_equal "product", fields[:audience]
    assert_equal "liknbj", fields[:link_id]
    assert_raises(RuntimeError) { post("audience" => "unknown").fields }
  end

  # Replace the transport so tests cannot contact the API.
  def run_with_responses(*responses)
    @requests = []
    @responses = responses
    Net::HTTP.stub(:start, ->(*, &block) { block.call(self) }) do
      Gumroad.new("placeholder").create(post("newsletter" => true))
    end
  end

  def request(req)
    @requests << req
    assert_equal "Bearer placeholder", req["Authorization"]
    assert_equal "/v2/emails", req.path.split("?").first
    response = Net::HTTPOK.new("1.1", "200", "OK")
    response.instance_variable_set(:@read, true)
    response.body = JSON.generate({ success: true }.merge(@responses.shift))
    response
  end

  def test_draft_only
    run_with_responses(*Array.new(3, { emails: [] }), { email: { state: "draft" } })
    assert_equal %w[GET GET GET POST], @requests.map(&:method)
    data = URI.decode_www_form(@requests.last.body).to_h
    assert_equal %w[audience body draft subject], data.keys.sort
    assert_equal "true", data["draft"]
    assert_equal "all", data["audience"]
    assert_includes data["body"], "Work &amp; &lt;home&gt;"
    assert_includes data["body"], "https://jangelsb.dev/blog/switch-macs/"
  end

  def test_existing_link_on_later_page_prevents_creation
    run_with_responses({ emails: [], next_page_key: "next" }, { emails: [{ message: post.url }] })
    assert_equal %w[GET GET], @requests.map(&:method)
    assert_includes @requests.last.path, "page_key=next"
  end

  def test_unexpected_state_fails
    assert_raises(RuntimeError) do
      run_with_responses(*Array.new(3, { emails: [] }), { email: { state: "scheduled" } })
    end
  end
end
