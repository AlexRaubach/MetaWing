require 'rails_helper'

RSpec.describe 'Ranking filter params', type: :request do
  include_context 'meta scenario'

  ranking_paths = %i[ships_path ship_combos_path pilots_path upgrades_path]

  malformed = {
    'a non-date ranking_start'      => { ranking_start: 'notadate' },
    'an impossible ranking_end'     => { ranking_end: '2019-13-45' },
    'an array ranking_start'        => { ranking_start: ['2019-07-02'] },
    'a non-numeric tournament_type' => { tournament_type: 'abc' },
    'an array tournament_type'      => { tournament_type: ['1'] },
    'a non-numeric format_id'       => { format_id: '1; select 1' },
  }

  ranking_paths.each do |path|
    malformed.each do |description, params|
      it "responds 400 to #{description} on #{path}" do
        get send(path), params: params

        expect(response).to have_http_status(:bad_request)
      end
    end

    it "still accepts well-formed filters on #{path}" do
      get send(path), params: { ranking_start: '2019-07-02', ranking_end: Date.current.to_s, tournament_type: '1', format_id: '2' }

      expect(response).to have_http_status(:ok)
    end
  end
end
