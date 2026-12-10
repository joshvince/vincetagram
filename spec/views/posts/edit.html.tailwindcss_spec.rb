# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'posts/edit', type: :view do
  let(:user) { User.create!(name: 'Jo Bloggs', email: 'jo@example.com') }
  let(:post) do
    Post.create!(
      user:,
      caption: 'MyText',
      photo: nil
    )
  end

  before(:each) do
    assign(:post, post)
  end

  it 'renders the edit post form' do
    render

    assert_select 'form[action=?][method=?]', post_path(post), 'post' do
      assert_select 'textarea[name=?]', 'post[caption]'

      assert_select 'input[name=?]', 'post[photo]'
    end
  end
end
