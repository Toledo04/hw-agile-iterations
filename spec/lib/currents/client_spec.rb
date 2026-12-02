# frozen_string_literal: true

require 'rails_helper'
require 'webmock/rspec'

# These examples never call the real Currents API: WebMock answers every request.
# See https://github.com/bblimke/webmock#stubbing
RSpec.describe Currents::Client do
  subject(:client) { described_class.new('test-key') }

  let(:search_url) { 'https://api.currentsapi.services/v1/search' }
  let(:news) do
    Array.new(3) do |i|
      { 'id' => i.to_s, 'title' => "Title #{i}", 'url' => "https://example.com/#{i}",
        'description' => "Description #{i}", 'author' => 'AP', 'published' => '2026-11-20 10:00:00 +0000' }
    end
  end

  def stub_search(status: 200, body: { status: 'ok', news: news })
    stub_request(:get, search_url)
      .with(query: hash_including('keywords' => 'Padilla immigration'))
      .to_return(status: status, body: body.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  it 'errors without an api key' do
    expect { described_class.new(nil) }.to raise_error(ArgumentError)
  end

  it 'sends the API key as a Bearer token' do
    stub = stub_search.with(headers: { 'Authorization' => 'Bearer test-key' })
    client.search(keywords: 'Padilla immigration')
    expect(stub).to have_been_requested
  end

  it 'asks for only `limit` results' do
    stub = stub_search.with(query: hash_including('page_size' => '2'))
    client.search(keywords: 'Padilla immigration', limit: 2)
    expect(stub).to have_been_requested
  end

  it 'returns one result per article' do
    stub_search
    expect(client.search(keywords: 'Padilla immigration').size).to eq 3
  end

  it 'never returns more than `limit` articles' do
    stub_request(:get, /#{search_url}/).to_return(status: 200, body: { news: news }.to_json,
                                                  headers: { 'Content-Type' => 'application/json' })
    expect(client.search(keywords: 'Padilla immigration', limit: 2).size).to eq 2
  end

  # TODO: Add examples for the rest of Currents::Client#search:
  #   * it returns Currents::Article objects with a title, url and description;
  #   * it raises Currents::Error on a 401 or a 429 response.
end
