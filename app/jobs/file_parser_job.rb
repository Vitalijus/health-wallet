require_relative "../services/parser/file_parser"

class FileParserJob < ApplicationJob
  queue_as :default

  def perform(file_content)
    file = Parser::FileParser.new(file: file_content)
    file.import_data
  end
end
