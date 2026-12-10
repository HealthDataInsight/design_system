require 'will_paginate/array'

# Renders ds_pagination over a list of assistants, one per page.
module PaginationTestHelper
  def render_pagination(page:, count: 2, **options)
    assistants = (1..count).map { |n| Assistant.new(title: n.to_s) }
    @output_buffer = ds_pagination(assistants.paginate(page: page, per_page: 1), **options)
  end
end
