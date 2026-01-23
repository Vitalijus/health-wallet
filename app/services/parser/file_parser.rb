module Parser
  class FileParser
    attr_reader :errors, :results, :content

    def initialize(content:)
      @content = content
      @errors = errors
      @results = results
    end

    def parse_content
      @content
    end
  end
end
