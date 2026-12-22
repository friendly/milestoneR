# author_dates() and its helpers

test_that(".parse_lived(): plain, open, circa, BC, and vague values", {
  p <- milestoneR:::.parse_lived(c("1759-1823", "1945-", "c. 1930-2010", "1766-c.1810",
                                   "610BC-546BC", "190-120BC", "c.85-c.165", "1700s",
                                   "1971", NA))
  expect_equal(p$birth, c(1759, 1945, 1930, 1766, -610, -190, 85, NA, NA, NA))
  expect_equal(p$death, c(1823, NA, 2010, 1810, -546, -120, 165, NA, NA, NA))
  expect_equal(p$living, c(FALSE, TRUE, rep(FALSE, 8)))
})

test_that(".is_organization(): no given names and an organization's name", {
  org <- milestoneR:::.is_organization(
    c("American Statistical Association", "U.S. Bureau of the Census", "Hipparchus",
      "Buxton", "Office", "Playfair"),
    c(NA, NA, NA, NA, "Jane", "William"))
  expect_equal(org, c(TRUE, TRUE, FALSE, FALSE, FALSE, FALSE))
})

test_that("author_dates(): one row per author, organizations left out", {
  a <- author_dates()
  expect_named(a, c("aid", "name", "birth", "death", "lifespan", "living",
                    "organization", "milestones", "first", "group"))
  expect_false(anyDuplicated(a$aid) > 0)
  expect_false(any(a$organization))
  all <- author_dates(organizations = TRUE)
  expect_equal(nrow(all) - nrow(a), sum(all$organization))
  expect_true("American Statistical Association" %in% all$name[all$organization])
  expect_equal(levels(a$group), "All")
  expect_equal(attr(a, "by"), "All authors")
})

test_that("author_dates(): years, lifespans, milestones", {
  a <- author_dates()
  pf <- a[a$name == "Playfair, William", ]
  expect_equal(c(pf$birth, pf$death), c(1759, 1823))
  expect_equal(pf$milestones[[1]], c(1786, 1801))
  expect_equal(pf$first, 1786)
  # exact lifespan from the dates where both are known
  expect_equal(pf$lifespan, 63.8, tolerance = 0.01)
  # years only otherwise; living authors have no death and no lifespan
  expect_true(all(is.na(a$death[a$living])))
  expect_true(all(is.na(a$lifespan[a$living])))
  expect_true(all(a$lifespan > 0, na.rm = TRUE))
  hip <- a[a$name == "Hipparchus", ]
  expect_equal(c(hip$birth, hip$death), c(-190, -120))
})

test_that("author_dates(): a subset by data frame or by ids", {
  au <- as.data.frame(authors())
  sub <- au[au$lname %in% c("Playfair", "Minard", "Nightingale"), ]
  a1 <- author_dates(sub)
  a2 <- author_dates(sub$aid)
  expect_equal(a1, a2)
  expect_setequal(a1$aid, sub$aid)
  expect_error(author_dates(c(1, 99999)), "Unknown author ids")
  expect_error(author_dates("Playfair"), "data frame of authors")
  expect_error(author_dates(data.frame(aid = 1)), "columns")
})

test_that("author_dates(): by country, region, subject, aspect, list", {
  ctry <- author_dates(by = "country")
  expect_equal(attr(ctry, "by"), "Country")
  expect_true(all(c("UK", "USA", "France") %in% levels(ctry$group)))
  expect_equal(tail(levels(ctry$group), 1), "Other")
  expect_true(all(table(ctry$group)[setdiff(levels(ctry$group), "Other")] >= 5))
  expect_equal(as.character(ctry$group[ctry$name == "Playfair, William"]), "UK")

  reg <- author_dates(by = "region")
  expect_equal(levels(reg$group), c("Europe", "N. America", "Other"))
  expect_equal(as.character(reg$group[reg$name == "Minard, Charles Joseph"]), "Europe")

  subj <- author_dates(by = "subject")
  expect_equal(levels(subj$group), c("Physical", "Mathematical", "Human", "Other"))
  asp <- author_dates(by = "aspect")
  expect_equal(levels(asp$group),
               c("Cartography", "Statistics & Graphics", "Technology", "Other"))

  au <- as.data.frame(authors())
  pf <- au$aid[au$lname == "Playfair"]
  mn <- au$aid[au$lname == "Minard"]
  g <- author_dates(by = list(Playfair = pf, Minard = mn))
  expect_equal(nrow(g), 2)
  expect_equal(levels(g$group), c("Playfair", "Minard"))
  expect_error(author_dates(by = "nonesuch"), "is not \"country\"")
  expect_error(author_dates(by = list(pf)), "must be named")
})
