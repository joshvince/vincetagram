# frozen_string_literal: true

require 'rails_helper'
require 'support/photo_helpers'

RSpec.describe 'posts/index', type: :view do
  let(:user) { User.create!(name: 'Jo Bloggs', email: 'jo@example.com') }

  before(:each) do
    assign(:posts, [
             Post.create!(user:, caption: 'Low tide', photo: solid_photo(width: 300, height: 200, rgb: [1, 2, 3])),
             Post.create!(user:, caption: 'High tide', photo: solid_photo(width: 300, height: 200, rgb: [4, 5, 6]))
           ])
  end

  it 'renders each post with its caption and author' do
    render

    assert_select 'p.caption', text: 'Low tide', count: 1
    assert_select 'p.caption', text: 'High tide', count: 1
    assert_select 'b.person-name', text: 'Jo Bloggs', count: 2
  end
end
