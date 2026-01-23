require_relative "../services/parser/file_parser"

class FileParserJob < ApplicationJob
  queue_as :default

  def perform(file_content)
    file = Parser::FileParser.new(content: file_content)
    file.parse_content
  end
end
