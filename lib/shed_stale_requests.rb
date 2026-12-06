# Answers 503 straight away for requests that have already waited too long in
# Heroku's router and dyno queue, before the app does any work on them.
#
# Heroku's router gives up on a request 30 seconds after it arrived and answers
# H12, but the dyno still serves it once a thread frees up. During a crawler
# surge that turns into a spiral: the dyno spends its time on pages nobody will
# receive while every new request queues behind them and times out too.
# Dropping the stale ones lets the queue drain as soon as the surge eases.
class ShedStaleRequests
  def initialize(app, max_wait: 20)
    @app      = app
    @max_wait = max_wait
  end

  def call(env)
    waited = seconds_waited(env['HTTP_X_REQUEST_START'])
    return @app.call(env) unless waited && waited > @max_wait

    Rails.logger.warn("ShedStaleRequests: dropped #{env['REQUEST_METHOD']} #{env['PATH_INFO']} after #{waited.round(1)}s in queue")
    [503, { 'content-type' => 'text/plain', 'retry-after' => '30' }, ["MetaWing is busy, please try again shortly.\n"]]
  end

  private

  # Heroku sends milliseconds since the epoch; some proxies send "t=<seconds>".
  def seconds_waited(header)
    return nil if header.blank?

    started = Float(header.delete_prefix('t='), exception: false)
    return nil unless started&.positive?

    started /= 1000.0 if started > 1e11
    Time.now.to_f - started
  end
end
