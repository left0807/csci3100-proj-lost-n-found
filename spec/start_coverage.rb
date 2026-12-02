require "simplecov"

module StartCoverage
  def self.call(name)
    SimpleCov.command_name name
    SimpleCov.start "rails" do
      skip "/jobs/"
      skip "/channels/"
      skip "/mailers/"
    end
  end
end
