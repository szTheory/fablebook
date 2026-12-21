defmodule Fablebook.CatalogCoverageTest do
  use ExUnit.Case, async: false

  alias Fablebook.{Catalog, CatalogCitationFixtures}

  test "coverage reports per-section applicable, covered, waived and gaps" do
    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.CitedBook)

    assert [section] = catalog.coverage.sections
    assert section.section == "Fixture"
    assert section.applicable == [:happy, :one]
    assert section.covered == [:happy]
    assert section.waived == [:one]
    assert section.gaps == []
  end

  test "coverage is equal when the same Stories are passed in reverse order" do
    assert {:ok, catalog} = Catalog.build(CatalogCitationFixtures.CitedBook)

    forward = Catalog.coverage(catalog.stories, catalog.canon)
    reverse = Catalog.coverage(Enum.reverse(catalog.stories), catalog.canon)

    assert forward == reverse
  end
end
