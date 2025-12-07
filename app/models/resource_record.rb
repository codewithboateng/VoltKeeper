class ResourceRecord < ApplicationRecord
  self.abstract_class = true

  def row_number
    # Virtual attribute for CSS counters
    nil
  end
end
