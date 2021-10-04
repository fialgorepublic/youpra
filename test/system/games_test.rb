require "application_system_test_case"

class GamesTest < ApplicationSystemTestCase
  setup do
    @game = games(:one)
  end

  test "visiting the index" do
    visit games_url
    assert_selector "h1", text: "Games"
  end

  test "creating a Game" do
    visit games_url
    click_on "New Game"

    fill_in "Duration", with: @game.duration
    fill_in "Start date", with: @game.start_date
    fill_in "Start time", with: @game.start_time
    fill_in "Title", with: @game.title
    fill_in "Vanue", with: @game.vanue
    click_on "Create Game"

    assert_text "Game was successfully created"
    click_on "Back"
  end

  test "updating a Game" do
    visit games_url
    click_on "Edit", match: :first

    fill_in "Duration", with: @game.duration
    fill_in "Start date", with: @game.start_date
    fill_in "Start time", with: @game.start_time
    fill_in "Title", with: @game.title
    fill_in "Vanue", with: @game.vanue
    click_on "Update Game"

    assert_text "Game was successfully updated"
    click_on "Back"
  end

  test "destroying a Game" do
    visit games_url
    page.accept_confirm do
      click_on "Destroy", match: :first
    end

    assert_text "Game was successfully destroyed"
  end
end
