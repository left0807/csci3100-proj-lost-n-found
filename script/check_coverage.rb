require "simplecov"

SimpleCov.collate Dir["coverage/.resultset.json"] do
  skip "/jobs/"
  skip "/channels/"
  skip "/mailers/"
  minimum_coverage line: 80
end
