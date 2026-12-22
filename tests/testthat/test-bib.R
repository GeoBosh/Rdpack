context("bib")

test_that("bib works fine", {
    fn_Rdpack <- system.file("REFERENCES.bib", package = "Rdpack")
    bibs_Rdpack <- if(packageVersion("rbibutils") >= '2.1.1')
                       readBib(fn_Rdpack) else readBib(fn_Rdpack, encoding = "UTF-8")

    fn_rb <- system.file("REFERENCES.bib", package = "rbibutils")
    bibs_rb <- if(packageVersion("rbibutils") >= '2.1.1')
                   readBib(fn_rb) else readBib(fn_rb, encoding = "UTF-8")

    .toRd_styled(bibs_rb, "Rdpack")
    .toRd_styled(bibs_rb[["Rpackage:Rdpack"]], "Rdpack")

    ## 2025-11-11: argument 'style' removed from .toRd_styled()
    .toRd_styled(bibs_rb[["Rpackage:Rdpack"]], "rbibutils")
              # .toRd_styled(bibs_rb[["Rpackage:Rdpack"]], "rbibutils", style = "JSSRd")
    
    bibstyle_JSSRd()
    bibstyle_JSSLongNames("JSSLongNames")

    ## parenthesised
    expect_equal(insert_citeOnly("Rpackage:Rdpack", package = "rbibutils"),
                 "(Boshnakov 2020)")
    expect_equal(insert_citeOnly("Rpackage:Rdpack;nobrackets", package = "rbibutils"),
                 "Boshnakov 2020")
    ## using @
    expect_equal(insert_citeOnly("@see also @Rpackage:Rdpack", package = "rbibutils"),
                 "(see also Boshnakov 2020)")
    expect_equal(insert_citeOnly("@see also @Rpackage:Rdpack;nobrackets", package = "rbibutils"),
                 "see also Boshnakov 2020")

    expect_equal(insert_citeOnly("@see also @Rpackage:Rdpack among others;nobrackets", package = "rbibutils"),
                 "see also Boshnakov 2020 among others")

    ## textual
    expect_equal(insert_citeOnly("Rpackage:Rdpack;textual", package = "rbibutils"),
                 "Boshnakov (2020)")
    expect_equal(insert_citeOnly("@@Rpackage:Rdpack;textual", package = "rbibutils"),
                 "Boshnakov (2020)")

    ## more than one key
    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd;textual", package = "Rdpack"),
        "see also Boshnakov and Putman (2020) and Murdoch (2010)")

    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd, among others;textual", package = "Rdpack"),
        "see also Boshnakov and Putman (2020) and Murdoch (2010), among others")

    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd", package = "Rdpack"),
        "(see also Boshnakov and Putman 2020 and Murdoch 2010)")
    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd;textual", package = "Rdpack"),
        "see also Boshnakov and Putman (2020) and Murdoch (2010)")

    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd;textual", package = "Rdpack",
                                                              bibpunct = c("[", "]")),
        "see also Boshnakov and Putman [2020] and Murdoch [2010]")

    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd;nobrackets", package = "Rdpack"),
        "see also Boshnakov and Putman 2020 and Murdoch 2010")

    expect_equal(insert_citeOnly(
        "@see also @Rpackage:rbibutils and @parseRd;nobrackets", package = "Rdpack"),
        "see also Boshnakov and Putman 2020 and Murdoch 2010")

    ## use brackets instead of parentheses
    expect_equal(insert_citeOnly("Rpackage:Rdpack;textual", package = "rbibutils",
                                 bibpunct = c("[", "]")),
                 "Boshnakov [2020]")
    expect_equal(insert_citeOnly("Rpackage:Rdpack", package = "rbibutils",
                                 bibpunct = c("[", "]")),
                 "[Boshnakov 2020]")

    expect_equal(insert_citeOnly("Rpackage:Rdpack", package = "rbibutils",
                                 bibpunct = c("[", "]"), dont_cite = TRUE),
                 character(0))


    expect_error(insert_citeOnly("Rpackage:Rdpack;textual", bibpunct = c("[", "]")),
                 "argument 'package' must be provided")

    expect_error(insert_citeOnly(c("Rpackage:Rdpack;textual", "xxxxx"),
                 "`keys' must be a character string"))

    insert_ref("Rpackage:Rdpack", package = "rbibutils")

    ## missing keys
    if(getRversion() < "4.5.0")
        expect_warning(insert_ref("xxx", package = "rbibutils"))
    else # since R-devel c86938 the warning was changed to error
        expect_error(insert_ref("xxx", package = "rbibutils"))


    expect_warning(insert_citeOnly(
       "@see also @Rpackage:rbibutils and @parseRd;nobrackets @kikiriki", package = "Rdpack"))
        ## "possibly non-existing or duplicated key(s) in bib file from package ..."

    ## TODO: this tries to load package "xxx" and gives error but finishes ok and returns a
    ##       dummy reference, as expected.
    ##
    ##     Why and which instruction tries to load package "yyy"? Maybe in .Rd_styled?
    ##    It is sufficient that the package is installed, it doesn't need to be loadable.
    ## expect_warning(insert_ref("xxx", package = "yyy")) # missing package
    expect_warning(insert_ref("xxx", package = "yyy"))

    insert_all_ref(matrix(c("parseRd,Rpack:bibtex", "Rdpack"), ncol = 2))
    insert_all_ref(matrix(c("parseRd,Rpack:bibtex", "Rdpack"), ncol = 2), empty_cited = TRUE)


    class(bibs_rb) <- c("bibentryRd", class(bibs_rb))
    expect_output(print(bibs_rb))

    ## after the fix of issue #25:
    ##    (Diaz and López-Ibá{ñ}ez 2021) and Diaz and López-Ibá{ñ}ez (2021)
    ## (before the fix the braces were escaped and appeared in the rendered citation)
    expect_false(grepl("\\\\", insert_citeOnly("DiaLop2020ejor", "Rdpack")))
    expect_false(grepl("\\\\", insert_citeOnly("DiaLop2020ejor;textual", "Rdpack")))


    ## after fix of issue #26:
    ##     before the fix it was necessary to manually remove the backslash from \&, \_, etc.
    ##     in the bib file. Now the backslashes are removed by Rdpack
    ##
    ## fix in August 2023 for a change in R-devel (citation.R):
    ##     resaved 'dummyArticle.rds' and conditioned on R-devel r84986.
    ##
    ##     Previously the rendered version of the 'note' field contained a superfluous ' .'.
    ##     This was fixed in R-devel r84986 (or somewhat earlier).
    ##     After the change in R-devel, we get with the old dummyArticle.rds:
    ##       > waldo::compare(readRDS("tests/testthat/dummyArticle.rds"),
    ##                        insert_all_ref(matrix(c("dummyArticle", "Rdpack"), ncol = 2)))
    ##      lines(old) vs lines(new)
    ##      "A. ZZZ (2018)."
    ##      "\\dQuote{A relation between several fundamental constants: \\eqn{e^{i\\pi}=-1}.}"
    ##      "\\emph{A non-existent journal with the formula \\eqn{L_2} in its name & an ampersand which is preceded by a backslash in the bib file.}."
    ##      - "This reference does not exist. It is a test/demo that simple formulas in BibTeX files are OK. A formula in field 'note': \\eqn{c^2 = a^2 + b^2}. ."
    ##      + "This reference does not exist. It is a test/demo that simple formulas in BibTeX files are OK. A formula in field 'note': \\eqn{c^2 = a^2 + b^2}."
    ##
    ##     (notice '. .' at the end of the old string)
    if(is.numeric(svnrev <- R.Version()$'svn rev')  &&  svnrev >= 84986)
        expect_known_value(insert_all_ref(matrix(c("dummyArticle", "Rdpack"), ncol = 2)),
                           "dummyArticle.rds", update = FALSE)

    ## makeVignetteReference("Rdpack", 1)

})

test_that("urldate is not converted to url when url is missing (#40)", {
    bibstyle_JSSRd()
    bibstyle_JSSLongNames("JSSLongNames")

    ## @article with doi and urldate (Zotero pattern): .toRd_styled drops the
    ## doi.org url, which must not fall back to urldate via partial matching.
    be_doi <- rbibutils::charToBib('@article{benjamini2001,
      title = {The Control of the False Discovery Rate in Multiple Testing under Dependency},
      author = {Benjamini, Yoav and Yekutieli, Daniel},
      year = 2001,
      journal = {The Annals of Statistics},
      volume = {29},
      number = {4},
      pages = {1165--1188},
      doi = {10.1214/aos/1013699998},
      urldate = {2025-01-29}
    }', direct = TRUE, texChars = "Rdpack")

    for (pkg in c("Rdpack", "")) {
        rd <- .toRd_styled(be_doi, pkg)
        expect_match(rd, "\\\\doi\\{10\\.1214/aos/1013699998\\}")
        expect_false(grepl("\\\\url\\{", rd))
        expect_false(grepl("2025-01-29", rd, fixed = TRUE))
    }

    ## @article and @misc with urldate and neither doi nor url
    be_nodoi <- rbibutils::charToBib('@article{smith2020,
      author = {Smith, John},
      title = {Some Article},
      journal = {Some Journal},
      year = 2020,
      urldate = {2025-01-29}
    }', direct = TRUE, texChars = "Rdpack")
    expect_false(grepl("\\\\url\\{", .toRd_styled(be_nodoi, "Rdpack")))
    expect_false(grepl("\\\\url\\{", tools::toRd(be_nodoi, style = "JSSRd")))

    be_misc <- rbibutils::charToBib('@misc{doe2022,
      author = {Doe, Jane},
      title = {Misc Title},
      year = 2022,
      urldate = {2026-02-03}
    }', direct = TRUE, texChars = "Rdpack")
    expect_false(grepl("\\\\url\\{", .toRd_styled(be_misc, "Rdpack")))

    ## @online without url vs with url
    be_online_nourl <- rbibutils::charToBib('@online{n15,
      author = {Navarro, D.},
      title = {Learning statistics with R},
      year = 2015,
      urldate = {7-3-2021}
    }', direct = TRUE, texChars = "Rdpack")
    rd_online_nourl <- .toRd_styled(be_online_nourl, "Rdpack")
    expect_false(grepl("\\\\url\\{", rd_online_nourl))
    expect_match(rd_online_nourl, "\\(visited on 7-3-2021\\)")

    be_online_url <- rbibutils::charToBib('@online{n15url,
      author = {Navarro, D.},
      title = {Learning statistics with R},
      year = 2015,
      url = {https://learningstatisticswithr.com/},
      urldate = {7-3-2021}
    }', direct = TRUE, texChars = "Rdpack")
    rd_online_url <- .toRd_styled(be_online_url, "Rdpack")
    expect_match(rd_online_url, "\\\\url\\{https://learningstatisticswithr\\.com/\\}")
    expect_match(rd_online_url, "\\(visited on 7-3-2021\\)")

    ## Entry with explicit non-DOI url and urldate keeps the real url only
    be_real_url <- rbibutils::charToBib('@article{smith2021,
      author = {Smith, John},
      title = {Another Article},
      journal = {Some Journal},
      year = 2021,
      url = {https://example.com/paper},
      urldate = {2025-01-29}
    }', direct = TRUE, texChars = "Rdpack")
    rd_real_url <- .toRd_styled(be_real_url, "Rdpack")
    expect_match(rd_real_url, "\\\\url\\{https://example\\.com/paper\\}")
    expect_false(grepl("2025-01-29", rd_real_url, fixed = TRUE))
})

