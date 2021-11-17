class Prize < ApplicationRecord
  serialize :split_detail
  belongs_to :game

  enum split_type: {
    "winner take all" => "1",
    "equally split" => "2",
    "custom split" => "3"
  }

  enum tie_type: {
    "share victory" => "1",
    "each win the same prize" => "2",
    "we will do the following" => "3"
  }
end
