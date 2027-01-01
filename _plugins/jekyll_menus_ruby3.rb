# jekyll-menus 0.6.1 passe ses options dans un Hash positionnel,
# ce que Ruby 3 refuse pour des arguments nommés. On fait la conversion ici.
module JekyllMenusRuby3
  def _simple_front_matter_menu(menu, options = {}, **kwargs)
    super(menu, **options, **kwargs)
  end

  def _fill_front_matter_menu(menu, options = {}, **kwargs)
    super(menu, **options, **kwargs)
  end
end

Jekyll::Menus.prepend(JekyllMenusRuby3)
