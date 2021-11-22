def preload_game_match_time_checker(date_time)
  return nil if date_time.blank?

  (date_time >= DateTime.current) && (date_time <= (DateTime.current + 6.weeks))
end