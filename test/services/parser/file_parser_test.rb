require "test_helper"
require "pry"

class Parser::FileParserTest < ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile

  def setup
    @file = fixture_file_upload(
      Rails.root.join("test/fixtures/files/valid_data.txt"),
      "text/plain"
    )

    @file.rewind
    @parser = Parser::FileParser.new(file: @file)
  end

  test "file_is_valid? returns true for valid txt file" do
    assert @parser.file_is_valid?
    assert_empty @parser.errors
  end

  test "file_is_valid? returns false when file is missing" do
    parser = Parser::FileParser.new(file: nil)

    assert_not parser.file_is_valid?
    assert_includes parser.errors, "File is not present."
  end

  test "file_is_valid? returns false for invalid file type" do
    file = fixture_file_upload(
      Rails.root.join("test/fixtures/files/invalid_file.pdf"),
      "application/pdf"
    )

    parser = Parser::FileParser.new(file: file)

    assert_not parser.file_is_valid?
    assert_includes parser.errors, "File must be a .txt file."
  end

  test "import_data creates patient assessment and observations" do
    @file.rewind
    parser = Parser::FileParser.new(file: @file)

    assert_difference "Patient.count", 1 do
      assert_difference "Assessment.count", 1 do
        parser.import_data
      end
    end

    patient = Patient.first
    assessment = patient.assessments.first

    # Check embedded observations
    assert_equal 2, assessment.observations.count

    obs1 = assessment.observations.find { |o| o.code == "8480-6" }
    obs2 = assessment.observations.find { |o| o.code == "8462-4" }

    assert_equal "Blood Pressure (Systolic)", obs1.name
    assert_equal 120.0, obs1.value
    assert_equal "mmHg", obs1.units

    assert_equal "Blood Pressure (Diastolic)", obs2.name
    assert_equal 80.0, obs2.value
    assert_equal "mmHg", obs2.units
  end

  test "import_data updates existing observation instead of duplicating" do
    @file.rewind
    @parser.import_data

    # Re-import same data
    assert_no_difference "Patient.count" do
      assert_no_difference "Assessment.count" do
        @parser.import_data
      end
    end

    patient = Patient.first
    assessment = patient.assessments.first

    # Check that embedded observation was updated (not duplicated)
    observation = assessment.observations.find { |o| o.code == "8480-6" }

    assert_equal "Blood Pressure (Systolic)", observation.name
  end
end
