defmodule SubjectManagerWeb.AdminSubjectLiveTest do
  use SubjectManagerWeb.ConnCase

  import Phoenix.LiveViewTest
  import SubjectManager.SubjectsFixtures

  @create_attrs %{
    name: "New Subject",
    team: "Team X",
    position: "midfielder",
    bio: "A talented midfielder with great vision."
  }
  @update_attrs %{
    name: "Updated Subject",
    team: "Team Y",
    position: "defender",
    bio: "A solid defender known for leadership."
  }
  @invalid_attrs %{name: "A", bio: "short", team: nil, position: nil}

  defp create_subject(_) do
    subject = subject_fixture()
    %{subject: subject}
  end

  describe "Index" do
    setup [:create_subject]

    test "lists all subjects", %{conn: conn, subject: subject} do
      {:ok, _index_live, html} = live(conn, ~p"/admin/subjects")

      assert html =~ "Listing Subjects"
      assert html =~ subject.name
    end

    test "creates a new subject", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/subjects")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Subject")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/subjects/new")

      assert render(form_live) =~ "New Subject"

      assert form_live
             |> form("#subject-form", subject: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#subject-form", subject: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/subjects")

      html = render(index_live)
      assert html =~ "Subject created successfully"
      assert html =~ "New Subject"
    end

    test "updates subject in listing", %{conn: conn, subject: subject} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/subjects")

      assert {:ok, form_live, _} =
               index_live
               |> element("#subjects-#{subject.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/admin/subjects/#{subject}/edit")

      assert render(form_live) =~ "Edit Subject"

      assert form_live
             |> form("#subject-form", subject: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#subject-form", subject: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/admin/subjects")

      html = render(index_live)
      assert html =~ "Subject updated successfully"
      assert html =~ "Updated Subject"
    end

    test "deletes subject in listing", %{conn: conn, subject: subject} do
      {:ok, index_live, _html} = live(conn, ~p"/admin/subjects")

      assert index_live
             |> element("#subjects-#{subject.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#subjects-#{subject.id}")
    end
  end
end
