\name{assembly_stats}
\alias{assembly_stats}
\title{Summarise contig lengths}
\usage{assembly_stats(lengths)}
\arguments{\item{lengths}{A nonempty numeric vector of finite positive whole lengths in bases.}}
\value{A data frame with contig count, total bases, N50 in bases and L50 in contigs.}
\description{Summarise contig lengths.}
\examples{assembly_stats(c(2, 8, 10))}
