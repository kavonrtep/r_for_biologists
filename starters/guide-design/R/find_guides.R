# Functions for the guide design. Task 2 of the assignment: write pam_sites() here,
# and its test in tests/test_guides.R. scripts/find_guides.R uses what you write.

# pam_sites(dna, strand) finds every Cas9 site on one strand of a DNAString.
#
# dna     a DNAString, the whole locus.
# strand  "+" or "-".
#
# It returns a data frame with one row per site and the columns strand, proto_start,
# proto_end, pam_start, cut_after (the last base before the cut) and protospacer,
# all in locus coordinates, 1-based. On the minus strand the protospacer is written
# as the guide reads it, which means reverse-complemented.
#
# Hint: on the plus strand a site reads [20 bases]NGG, so the protospacer ends just
# before the PAM; on the minus strand the same site reads CCN[20 bases] on the plus
# strand. matchPattern("NGG", dna, fixed = FALSE) matches the ambiguity code N, and
# start() gives the positions. Cas9 cuts between the 17th and 18th base of the
# protospacer, three bases before the PAM. Drop the sites that would run off the end
# of the sequence.
pam_sites <- function(dna, strand) {
  stop("pam_sites() is not written yet: task 2 of TASKS.md.", call. = FALSE)
}
