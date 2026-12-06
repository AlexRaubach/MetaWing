require 'rails_helper'

RSpec.describe 'Shedding requests that queued too long', type: :request do
  def queued_for(seconds)
    { 'X-Request-Start' => ((Time.now.to_f - seconds) * 1000).round.to_s }
  end

  it 'answers 503 without running the app when the request waited more than 20s' do
    expect(Rankers::ShipsRanker).not_to receive(:new)

    get ships_path, headers: queued_for(25)

    expect(response).to have_http_status(:service_unavailable)
    expect(response.headers['retry-after']).to eq('30')
  end

  it 'serves requests that waited less than that' do
    get about_path, headers: queued_for(2)

    expect(response).to have_http_status(:ok)
  end

  it 'understands the t=<seconds> form some proxies send' do
    get about_path, headers: { 'X-Request-Start' => "t=#{Time.now.to_f - 25}" }

    expect(response).to have_http_status(:service_unavailable)
  end

  it 'serves requests without the header or with a garbled one' do
    get about_path
    expect(response).to have_http_status(:ok)

    get about_path, headers: { 'X-Request-Start' => 'garbage' }
    expect(response).to have_http_status(:ok)
  end
end
