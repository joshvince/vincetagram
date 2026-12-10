# frozen_string_literal: true

require 'rails_helper'
require 'support/photo_helpers'

RSpec.describe 'posts/show', type: :view do
  let(:user) { User.create!(name: 'Jo Bloggs', email: 'jo@example.com') }

  before(:each) do
    assign(:post, Post.create!(user:, caption: 'Low tide',
                                      photo: solid_photo(width: 300, height: 200, rgb: [1, 2, 3])))
  end

  it 'renders the caption and its author to someone signed out' do
    without_partial_double_verification { allow(view).to receive(:current_user).and_return(nil) }

    render

    assert_select 'p.caption', text: 'Low tide'
    assert_select 'b.person-name', text: 'Jo Bloggs'
  end
end
