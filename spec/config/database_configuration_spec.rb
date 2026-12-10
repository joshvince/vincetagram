# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'config/database.yml' do
  around do |example|
    original_url = ENV.fetch('DATABASE_URL', nil)
    ENV['DATABASE_URL'] = 'postgres://postcard:secret@db.example.com/postcard_production'
    example.run
  ensure
    ENV['DATABASE_URL'] = original_url
  end

  def primary_database_config_in(env)
    allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new(env))
    configurations = ActiveRecord::DatabaseConfigurations.new(Rails.application.config.database_configuration)
    configurations.configs_for(env_name: env, name: 'primary')
  end

  it 'keeps development on the local database when DATABASE_URL is set' do
    config = primary_database_config_in('development')

    expect(config.database).to eq('postcard_development')
    expect(config.host).to be_nil
  end

  it 'keeps test on the local database when DATABASE_URL is set' do
    config = primary_database_config_in('test')

    expect(config.database).to eq('postcard_test')
    expect(config.host).to be_nil
  end

  it 'points production at DATABASE_URL' do
    config = primary_database_config_in('production')

    expect(config.database).to eq('postcard_production')
    expect(config.host).to eq('db.example.com')
  end
end
