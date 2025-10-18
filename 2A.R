# ===================================================================
# PHÂN TÍCH VĂN BẢN TIẾNG VIỆT VỚI udpipe
# ===================================================================

# -------------------------------------------------------------------
# BƯỚC 1: CÀI ĐẶT VÀ LOAD THƯ VIỆN
# -------------------------------------------------------------------

# Cài đặt thư viện (chỉ chạy 1 lần)
install.packages("udpipe")
install.packages("lattice")
install.packages("igraph")
install.packages("ggraph")
install.packages("wordcloud")

# Load thư viện
library(udpipe)
library(lattice)
library(igraph)
library(ggraph)
library(wordcloud)