defmodule Fablebook.CatalogCitationsTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, CatalogCitationFixtures}

  test "a canon-backed Book whose Screen Scenario cites the canon builds with an ok citation status" do
    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.CitedBook)

    assert catalog.coverage.citations.status == :ok
    assert catalog.coverage.citations.waived == 0
    assert catalog.coverage.orphan_personas == []
    assert catalog.coverage.uncovered_jobs == []
  end
end
