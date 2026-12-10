# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'posts/index', type: :view do
  let(:user) { User.create!(name: 'Jo Bloggs', email: 'jo@example.com') }

  before(:each) do
    assign(:posts, [
             Post.create!(
               user:,
               caption: 'MyText',
               photo: nil
             ),
             Post.create!(
               user:,
               caption: 'MyText',
               photo: nil
             )
           ])
  end

  it 'renders a list of posts' do
    render
    cell_selector = Rails::VERSION::STRING >= '7' ? 'div>p' : 'tr>td'
    assert_select cell_selector, text: Regexp.new('MyText'), count: 2
    assert_select cell_selector, text: Regexp.new(nil.to_s), count: 2
  end
end
