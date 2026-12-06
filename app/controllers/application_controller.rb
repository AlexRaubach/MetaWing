class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  before_action :check_maintenance_mode

  # Dates and ids go straight into SQL bind values, so anything malformed would
  # make Postgres raise and the request 500. Reject those up front with a 400.
  def ranking_configuration
    @ranking_configuration ||= {
      large_tournament_multiplier: params['large_tournament_multiplier'].nil?   ? true                 : (params['large_tournament_multiplier'] == 'true'),
      widespread_use_multiplier:   params['widespread_use_multiplier'].nil?     ? true                 : (params['widespread_use_multiplier'] == 'true'),
      use_ranking_data:            params['use_ranking_data'].blank?            ? 'all'                : params['use_ranking_data'],
      ranking_start:               date_param('ranking_start') || 1.month.ago.to_date,
      ranking_end:                 date_param('ranking_end') || Time.current.to_date,
      tournament_type:             id_param('tournament_type'),
      format_id:                   id_param('format_id'),
    }
  end
  helper_method :ranking_configuration

  def raw_ranking_configuration
    Hash[{
      large_tournament_multiplier:
        params['large_tournament_multiplier'].blank? || (params['large_tournament_multiplier'] == 'true')    ? nil : params['large_tournament_multiplier'],
      widespread_use_multiplier:
        params['widespread_use_multiplier'].blank?   || (params['widespread_use_multiplier'] == 'true')      ? nil : params['widespread_use_multiplier'],
      use_ranking_data:
        params['use_ranking_data'].blank?            || params['use_ranking_data'] == 'all'                  ? nil : params['use_ranking_data'],
      ranking_start:
        params['ranking_start'].blank?               || params['ranking_start'] == 1.months.ago.to_date.to_s ? nil : params['ranking_start'],
      ranking_end:
        params['ranking_end'].blank?                 || params['ranking_end'] == Time.current.to_date.to_s   ? nil : params['ranking_end'],
      tournament_type:
        params['tournament_type'].blank?                                                                     ? nil : params['tournament_type'],
      format_id:
        params['format_id'].blank?                                                                     ? nil : params['format_id'],
    }.reject { |_k, v| v.nil? }]
  end
  helper_method :raw_ranking_configuration

  private

  def date_param(name)
    value = params[name]
    return nil if value.blank?
    raise ActionController::BadRequest, "#{name} must be a YYYY-MM-DD date" unless value.is_a?(String)

    Date.iso8601(value)
  rescue ArgumentError # Date::Error, or an overlong string
    raise ActionController::BadRequest, "#{name} must be a YYYY-MM-DD date"
  end

  def id_param(name)
    value = params[name]
    return nil if value.blank?
    raise ActionController::BadRequest, "#{name} must be a numeric id" unless value.is_a?(String) && value.match?(/\A\d+\z/)

    value
  end

  def check_maintenance_mode
    # if KeyValueStoreRecord.get('maintenance')
    #   redirect_to maintenance_mode_path
    # end
  end
end
