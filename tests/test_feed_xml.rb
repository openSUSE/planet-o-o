# frozen_string_literal: true

require 'jekyll'
require 'minitest/autorun'
require 'nokogiri'

# Feed readers must be able to parse and display the author as plain text.
class FeedXmlTest < Minitest::Test
  AUTHOR = 'DSA Metro Cincinnati & Northern Kentucky'

  def test_atom_author_with_ampersand
    feed = render_feed('atom.xml')
    names = feed.xpath('/atom:feed/atom:entry/atom:author/atom:name', 'atom' => 'http://www.w3.org/2005/Atom')

    assert_equal [AUTHOR], names.map(&:text)
  end

  def test_rss_creator_with_ampersand
    feed = render_feed('rss20.xml')
    names = feed.xpath('/rss/channel/item/dc:creator', 'dc' => 'http://purl.org/dc/elements/1.1/')

    assert_equal [AUTHOR], names.map(&:text)
  end

  private

  def render_feed(filename)
    config = Jekyll.configuration(
      'source' => File.expand_path('..', __dir__),
      'skip_config_files' => true,
      'disable_disk_cache' => true,
      'safe' => true
    )
    site = Jekyll::Site.new(config)
    layout = Jekyll::Layout.new(site, '_layouts', filename)
    context = {
      'page' => { 'locale' => { 'name' => 'Global' } },
      'paginator' => { 'posts' => [{ 'author' => AUTHOR }] }
    }
    xml = Liquid::Template.parse(layout.content).render!(context, registers: { site: site }, strict_filters: true)
    Nokogiri::XML(xml) { |options| options.strict.nonet }
  end
end
