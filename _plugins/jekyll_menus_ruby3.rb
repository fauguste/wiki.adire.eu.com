# frozen_string_literal: true

# jekyll-menus 0.6.1 (latest release) passes option hashes where keyword
# arguments are expected, which raises an ArgumentError since Ruby 3.0.
# The fix is merged upstream but has never been released.
# Delete this file once a fixed version of the gem is available.
require "jekyll-menus"

module JekyllMenusRuby3
  private

  def _simple_front_matter_menu(menu, options = {})
    super(menu, **options)
  end

  def _fill_front_matter_menu(val, options = {})
    super(val, **options)
  end
end

Jekyll::Menus.prepend(JekyllMenusRuby3)
