require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "should get index" do
    get root_url
    assert_response :success
  end

  test "displays app name" do
    get root_url
    assert_match "Health Wallet", response.body
  end

  test "uploads valid txt file and enqueues parser job" do
    file = fixture_file_upload(
      Rails.root.join("test/fixtures/files/valid_data.txt"),
      "text/plain"
    )

    assert_enqueued_with(job: FileParserJob) do
      post upload_path, params: { file: file }
    end

    assert_redirected_to patients_path
    follow_redirect!

    assert_not_nil flash[:notice]
    assert_equal "Thank you. File is uploaded.", flash[:notice]
  end

  test "shows error when file is missing" do
    post upload_path

    assert_redirected_to patients_path
    follow_redirect!

    assert flash[:alert].present?
    assert_includes flash[:alert], "File is not present."
  end

  test "shows error when file is not txt" do
    file = fixture_file_upload(
      Rails.root.join("test/fixtures/files/invalid_file.pdf"),
      "application/pdf"
    )

    post upload_path, params: { file: file }

    assert_redirected_to patients_path
    follow_redirect!

    assert flash[:alert].present?
    assert_includes flash[:alert], "File must be a .txt file."
  end
end
