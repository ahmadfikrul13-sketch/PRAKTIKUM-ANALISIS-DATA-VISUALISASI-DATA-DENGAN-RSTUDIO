# ============================================================================
# LEMBAR KERJA PRAKTIKUM ANALISIS DATA: VISUALISASI DATA DENGAN RSTUDIO
# BERDASARKAN: SIntaks Visualisasi Data.R (data simulasi penjualan UMKM)
# ============================================================================
# Nama mahasiswa : Ahmad Fikrulkhair
# NIM            : 250907502003
# Kelas          : A
# Tanggal        : 30 Oktober 2026
#
# PETUNJUK UMUM
# 1. Simpan salinan berkas ini dengan nama NIM_Nama_Latihan_Visualisasi.R.
# 2. Jalankan BAGIAN 1 dan BAGIAN 2 terlebih dahulu. Keduanya sudah lengkap.
# 3. Kerjakan latihan secara berurutan (1 sampai 27) menggunakan Ctrl+Enter
#    pada satu blok grafik. Jangan menjalankan seluruh skrip sebelum semua
#    penanda ISI_SENDIRI diganti.
# 4. Penanda "ISI_SENDIRI" berarti harus diganti TEKS di dalam tanda kutip.
#    Contoh format isian warna: "navy" atau "#336699"; judul berupa kalimat.
# 5. Penanda ISI_SENDIRI tanpa tanda kutip harus diganti NILAI R yang sesuai:
#    angka (misalnya 0.7 atau 12) atau logika TRUE/FALSE tanpa tanda kutip.
#    Jangan menulis angka dengan koma desimal (gunakan 0.7, bukan 0,7).
# 6. Parameter yang sudah ada boleh dipelajari tetapi jangan mengubah nama
#    variabel/dataset, operator pipa %>%, maupun urutan perhitungan utama.
# 7. Tanda + menggabungkan lapisan ggplot; %>% meneruskan tabel ke fungsi
#    berikut; koma memisahkan argumen; dan tanda kurung menutup fungsi.
# 8. Jalankan setiap grafik, amati hasilnya, dan siapkan penjelasan singkat
#    tentang tujuan, temuan, serta alasan memilih pengaturan visualnya.
# 9. Jika muncul error 'object ISI_SENDIRI not found', cari penanda yang
#    belum diisi. Jika muncul 'Unknown colour', periksa nama/kode warna.
# 10. Data yang digunakan bersifat SIMULASI. Temuan tidak boleh disimpulkan
#     sebagai kondisi empiris UMKM Makassar, Gowa, atau Maros.
#
# CATATAN DATA: dataset asli memuat 365 baris, masing-masing satu transaksi
# pada setiap tanggal selama 2025. Oleh karena itu, grafik penjualan harian
# memvisualisasikan satu nilai transaksi per tanggal dalam data simulasi.
# Peringatan: singkatan bulan format(Tanggal, "%b") dapat dipengaruhi locale.
# Jika nama bulan menjadi NA, diskusikan pengaturan bahasa R dengan dosen.
# ============================================================================


# ============================================================
# PRAKTIKUM ANALISIS DATA: VISUALISASI DATA DENGAN RSTUDIO (LATIHAN)
# Dataset: Simulasi Penjualan UMKM
# ============================================================

# ============================================================
# BAGIAN 1. INSTALASI DAN PEMANGGILAN PAKET
# ============================================================

# c() membentuk vektor nama empat paket yang dipakai selama praktikum.
paket <- c("ggplot2", "dplyr", "tidyr", "plotly")

# Membuat daftar paket yang belum tersedia di komputer.
paket_belum_ada <- paket[
# %in% memeriksa keanggotaan paket; ! membalik hasilnya (paket yang tidak ada).
  !paket %in% installed.packages()[, "Package"]
]

# Menjalankan instalasi hanya bila ada paket yang belum terpasang.
if (length(paket_belum_ada) > 0) {
# Mengunduh dan memasang paket yang belum tersedia; membutuhkan internet.
  install.packages(paket_belum_ada)
}

# Memanggil ggplot2 untuk menyusun grafik berlapis.
library(ggplot2)
# Memanggil dplyr untuk mengolah dan meringkas data.
library(dplyr)
# Memanggil tidyr untuk mengubah bentuk tabel, termasuk pivot_longer().
library(tidyr)
# Memanggil plotly untuk membuat grafik interaktif.
library(plotly)

# Mengatur tema minimal sebagai tampilan awal seluruh grafik ggplot.
theme_set(theme_minimal())


# ============================================================
# BAGIAN 2. MEMBUAT DATA SIMULASI
# ============================================================

# Menetapkan seed acak agar hasil simulasi dapat direproduksi.
set.seed(123)

# Menentukan jumlah pengamatan yang disimulasikan, yakni 365 baris.
n <- 365

# Menggabungkan seluruh variabel simulasi menjadi satu data frame.
data_umkm <- data.frame(
# Membuat urutan tanggal harian sebagai nilai variabel Tanggal.
  Tanggal = seq(
# Mengubah tanggal awal menjadi objek Date.
    as.Date("2025-01-01"),
# Menetapkan selang antartanggal sebesar satu hari.
    by = "day",
# Menentukan banyaknya tanggal sesuai nilai n.
    length.out = n
  ),
# Mengambil sampel acak nama produk dari daftar kategori.
  Produk = sample(
# Menetapkan empat kategori produk yang mungkin terpilih.
    c("Makanan", "Minuman", "Pakaian", "Aksesori"),
# Mengambil n nilai dengan pengembalian sehingga nilai dapat berulang.
    n, replace = TRUE
  ),
# Mengambil sampel acak wilayah tempat transaksi.
  Wilayah = sample(
# Menetapkan tiga nama wilayah sebagai kandidat sampel.
    c("Makassar", "Gowa", "Maros"),
# Mengambil n nilai dengan pengembalian sehingga nilai dapat berulang.
    n, replace = TRUE
  ),
# Mengambil sampel acak metode pembayaran transaksi.
  Metode = sample(
# Menetapkan tiga kategori metode pembayaran.
    c("Tunai", "Transfer", "E-Wallet"),
# Mengambil n nilai dengan pengembalian sehingga nilai dapat berulang.
    n, replace = TRUE
  ),
# Membuat jumlah unit transaksi berupa bilangan acak dari 1 sampai 20.
  Jumlah = sample(1:20, n, replace = TRUE),
# Membuat nilai Harga melalui pemilihan acak dari daftar harga.
  Harga = sample(
# Menyusun pilihan harga dari Rp10.000 hingga Rp100.000 dengan selang Rp5.000.
    seq(10000, 100000, by = 5000),
# Mengambil n nilai dengan pengembalian sehingga nilai dapat berulang.
    n, replace = TRUE
  )
)

# Mengalirkan data_umkm ke tahap transformasi berikutnya melalui pipa %>%.
data_umkm <- data_umkm %>%
# Menambahkan beberapa kolom turunan ke dataset.
  mutate(
# Menghitung nilai rupiah transaksi sebagai kuantitas dikalikan harga.
    Penjualan = Jumlah * Harga,
# Membentuk kode periode tahun-bulan, misalnya 2025-01.
    Bulan = format(Tanggal, "%Y-%m"),
# Membuat kategori bulan berurutan untuk keperluan visualisasi.
    Nama_Bulan = factor(
# Mengambil singkatan bulan dari tanggal; hasil bergantung pengaturan bahasa sistem.
      format(Tanggal, "%b"),
# Menentukan urutan level kategori bulan Januari hingga Desember.
      levels = c(
# Memasukkan enam singkatan bulan pertama sesuai standar bahasa Inggris.
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
# Memasukkan enam singkatan bulan berikutnya sesuai standar bahasa Inggris.
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
      )
    )
  )

# Memeriksa dataset
# Menampilkan enam baris pertama untuk memeriksa isi dataset.
head(data_umkm)
# Menampilkan struktur, kelas variabel, dan beberapa nilai setiap kolom.
str(data_umkm)
# Menyajikan ringkasan deskriptif seluruh variabel.
summary(data_umkm)


# ============================================================
# BAGIAN 3. VISUALISASI DATA KATEGORIK
# ============================================================

# ------------------------------------------------------------
# 1. BAR CHART: FREKUENSI TRANSAKSI PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 01 | TUJUAN: Membandingkan frekuensi transaksi setiap kategori produk.
# PETUNJUK MODIFIKASI:
#   1. Pilih warna batang (misalnya nama warna R atau kode heksadesimal).
#   2. Tentukan lebar batang antara 0,2 dan 1.
#   3. Tuliskan judul serta nama kedua sumbu dengan kata-kata Anda sendiri.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Mengirim dataset transaksi ke tahap perhitungan frekuensi.
frekuensi_produk <- data_umkm %>%
# Menghitung banyaknya baris transaksi untuk setiap kategori produk.
  count(Produk)

# Menggunakan tabel frekuensi: Produk sebagai kategori dan n sebagai jumlahnya.
ggplot(frekuensi_produk, aes(x = Produk, y = n)) +
# Menggambar satu batang untuk tiap kategori dengan tinggi sebesar frekuensi transaksi.
  geom_col(fill = "steelblue", width = 0.6) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Frekuensi Transaksi per Kategori Produk (Data Simulasi UMKM 2025)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Kategori Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Jumlah Transaksi"
  )


# ------------------------------------------------------------
# 2. PIE CHART: PROPORSI TRANSAKSI PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 02 | TUJUAN: Menampilkan proporsi transaksi untuk empat kategori produk.
# PETUNJUK MODIFIKASI:
#   1. Tentukan lebar batang pembentuk diagram lingkaran (gunakan 1 jika ingin lingkaran penuh).
#   2. Pilih palet warna yang tersedia pada RColorBrewer (misalnya Set2, Pastel1, atau Dark2).
#   3. Buat judul dan nama legenda sesuai interpretasi Anda.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memasukkan tabel frekuensi hasil perhitungan count(Produk).
  frekuensi_produk,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = "", y = n, fill = Produk)
) +
# Menggambar dasar pie chart sebagai batang yang akan diputar; isi lebar batang.
  geom_col(width = 1) +
# ISI SENDIRI: gunakan nama palet RColorBrewer yang valid untuk kategori.
  scale_fill_brewer(palette = "Set2") +
# Mengubah batang bertumpuk menjadi irisan lingkaran menurut nilai y.
  coord_polar(theta = "y") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Proporsi Transaksi per Kategori Produk (Data Simulasi)",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Kategori Produk"
  ) +
# Menghapus sumbu dan latar untuk tampilan diagram lingkaran.
  theme_void()


# ------------------------------------------------------------
# 3. STACKED BAR CHART: PRODUK PER WILAYAH
# ------------------------------------------------------------
#
# LATIHAN 03 | TUJUAN: Membandingkan jumlah transaksi per wilayah serta komposisi produknya.
# PETUNJUK MODIFIKASI:
#   1. Ubah lebar batang (0,2 sampai 1).
#   2. Pilih palet warna kategorik yang cocok (misalnya Set1 atau Set2).
#   3. Buat judul yang menjelaskan objek, ukuran, dan wilayah pengamatan.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Wilayah, fill = Produk)) +
# Menghitung frekuensi baris secara otomatis; mahasiswa menentukan lebar batang.
  geom_bar(width = 0.7) +
# ISI SENDIRI: gunakan nama palet RColorBrewer yang valid untuk kategori.
  scale_fill_brewer(palette = "Set1") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Jumlah Transaksi dan Komposisi Produk di Makassar, Gowa, dan Maros (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Wilayah",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Jumlah Transaksi",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Produk"
  )


# ------------------------------------------------------------
# 4. 100% STACKED BAR CHART: PROPORSI PRODUK PER WILAYAH
# ------------------------------------------------------------
#
# LATIHAN 04 | TUJUAN: Membandingkan persentase kategori produk pada setiap wilayah.
# PETUNJUK MODIFIKASI:
#   1. Tentukan lebar batang (0,2 sampai 1).
#   2. Pilih sendiri palet warna kategorik.
#   3. Ganti judul agar menekankan perbandingan proporsi, bukan nilai nominal.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Wilayah, fill = Produk)) +
# Membuat batang bertumpuk dengan tinggi total 100 persen untuk setiap wilayah.
  geom_bar(position = "fill", width = 0.7) +
# ISI SENDIRI: gunakan nama palet RColorBrewer yang valid untuk kategori.
  scale_fill_brewer(palette = "Set2") +
# Mengatur bagaimana angka pada sumbu y ditampilkan.
  scale_y_continuous(labels = scales::percent) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Perbandingan Proporsi Produk antarwilayah: Makassar, Gowa, dan Maros (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Wilayah",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Proporsi",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Produk"
  )


# ------------------------------------------------------------
# 5. GROUPED BAR CHART: TRANSAKSI PER PRODUK DAN WILAYAH
# ------------------------------------------------------------
#
# LATIHAN 05 | TUJUAN: Membandingkan jumlah transaksi antarkategori produk untuk setiap wilayah.
# PETUNJUK MODIFIKASI:
#   1. Tentukan lebar batang yang sesuai untuk kelompok yang berdampingan.
#   2. Pilih palet warna agar ketiga wilayah mudah dibedakan.
#   3. Susun judul yang informatif dan tidak sama dengan judul contoh.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Produk, fill = Wilayah)) +
# Menempatkan batang antarkelompok berdampingan agar mudah dibandingkan.
  geom_bar(position = "dodge", width = 0.8) +
# ISI SENDIRI: gunakan nama palet RColorBrewer yang valid untuk kategori.
  scale_fill_brewer(palette = "Dark2") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Transaksi Setiap Produk Menurut Wilayah Penjualan (Data Simulasi 2025)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Jumlah Transaksi",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Wilayah"
  )


# ------------------------------------------------------------
# 6. BAR CHART HORIZONTAL: TOTAL PENJUALAN PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 06 | TUJUAN: Memeringkat kategori produk berdasarkan total rupiah penjualan.
# PETUNJUK MODIFIKASI:
#   1. Pilih warna dan lebar batang horizontal (0,2 sampai 1).
#   2. Tulis judul grafik dan keterangan sumbu vertikal sesuai konteks penjualan.
#   3. Amati kategori dengan total penjualan tertinggi dan terendah.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menyimpan hasil pengolahan data ke objek R agar dapat dipakai pada grafik.
ringkasan_produk <- data_umkm %>%
# Mengelompokkan baris data sebelum menghitung statistik tiap kelompok.
  group_by(Produk) %>%
# Menghitung statistik ringkas menjadi satu baris per kelompok.
  summarise(
# Menjumlahkan nilai penjualan untuk setiap kategori/periode kelompok.
    Total_Penjualan = sum(Penjualan),
# Menghapus status pengelompokan setelah proses peringkasan.
    .groups = "drop"
  )

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memakai ringkasan total penjualan per kategori produk.
  ringkasan_produk,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = reorder(Produk, Total_Penjualan),
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = Total_Penjualan
  )
) +
# Memvisualisasikan total penjualan yang sudah dihitung; isi warna dan lebar batang.
  geom_col(fill = "seagreen", width = 0.6) +
# Menukar orientasi sumbu sehingga grafik batang menjadi horizontal.
  coord_flip() +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Peringkat Total Penjualan Menurut Kategori Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Kategori Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Total Penjualan (Rp)"
  )


# ============================================================
# BAGIAN 4. VISUALISASI DATA NUMERIK
# ============================================================

# ------------------------------------------------------------
# 7. HISTOGRAM: DISTRIBUSI PENJUALAN
# ------------------------------------------------------------
#
# LATIHAN 07 | TUJUAN: Memeriksa bentuk distribusi nilai penjualan transaksi.
# PETUNJUK MODIFIKASI:
#   1. Pilih banyaknya kelas histogram, misalnya antara 10 dan 30.
#   2. Pilih warna isi dan garis batas batang yang kontras.
#   3. Ganti judul, lalu jelaskan secara lisan pola sebarannya.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Penjualan)) +
# Membuat histogram distribusi satu variabel numerik.
  geom_histogram(
# Menentukan jumlah kelas histogram; isi bilangan bulat positif.
    bins = 20,
# Mengatur warna isi elemen; isi nama warna atau kode heksadesimal.
    fill = "skyblue",
# Mengatur warna garis atau titik yang sedang didefinisikan.
    color = "navy"
  ) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Distribusi Nilai Penjualan per Transaksi (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Penjualan (Rp)",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Frekuensi"
  )


# ------------------------------------------------------------
# 8. DENSITY PLOT: KEPADATAN PENJUALAN
# ------------------------------------------------------------
#
# LATIHAN 08 | TUJUAN: Melihat bentuk sebaran penjualan melalui kurva kepadatan.
# PETUNJUK MODIFIKASI:
#   1. Pilih warna daerah di bawah kurva.
#   2. Tentukan tingkat transparansi alpha antara 0 dan 1.
#   3. Ganti judul dan perhatikan bagian distribusi dengan kepadatan terbesar.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Penjualan)) +
# Membuat kurva kepadatan dan isian bertransparansi yang dipilih.
  geom_density(fill = "forestgreen", alpha = 0.5) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Kepadatan Nilai Penjualan per Transaksi (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Penjualan (Rp)",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Kepadatan"
  )


# ------------------------------------------------------------
# 9. BOXPLOT: SEBARAN PENJUALAN PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 09 | TUJUAN: Membandingkan median, rentang antarkuartil, dan pencilan penjualan per produk.
# PETUNJUK MODIFIKASI:
#   1. Atur lebar boxplot antara 0,2 dan 1.
#   2. Tentukan warna titik pencilan (outlier).
#   3. Ganti judul dan identifikasi kategori dengan variasi yang lebih besar.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memasukkan seluruh catatan transaksi UMKM.
  data_umkm,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = Produk, y = Penjualan, fill = Produk)
) +
# Menggambar median, kuartil, whisker, dan titik pencilan berdasarkan kategori.
  geom_boxplot(width = 0.6, outlier.color = "red") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Sebaran Penjualan per Transaksi Menurut Kategori Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  ) +
# Menyembunyikan legenda karena kategori telah ditulis pada sumbu.
  theme(legend.position = "none")


# ------------------------------------------------------------
# 10. VIOLIN PLOT: DISTRIBUSI PENJUALAN PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 10 | TUJUAN: Menilai bentuk distribusi nilai penjualan pada tiap produk dengan violin plot.
# PETUNJUK MODIFIKASI:
#   1. Pilih TRUE atau FALSE untuk parameter trim tanpa tanda kutip.
#   2. Atur tingkat transparansi alpha antara 0 dan 1.
#   3. Ganti judul dan perhatikan lebar violin pada berbagai nilai penjualan.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memasukkan seluruh catatan transaksi UMKM.
  data_umkm,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = Produk, y = Penjualan, fill = Produk)
) +
# Menggambar kepadatan per kategori; trim mengatur pemangkasan ujung violin.
  geom_violin(trim = TRUE, alpha = 0.7) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Bentuk Distribusi Penjualan per Transaksi Menurut Kategori Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  ) +
# Menyembunyikan legenda karena kategori telah ditulis pada sumbu.
  theme(legend.position = "none")


# ------------------------------------------------------------
# 11. ECDF: DISTRIBUSI KUMULATIF PENJUALAN
# ------------------------------------------------------------
#
# LATIHAN 11 | TUJUAN: Membaca proporsi kumulatif transaksi berdasarkan nilai penjualan.
# PETUNJUK MODIFIKASI:
#   1. Tentukan warna garis fungsi distribusi kumulatif.
#   2. Atur ketebalan garis dengan bilangan positif, misalnya 0,5 sampai 2.
#   3. Buat judul baru dan jelaskan makna nilai 0,5 pada sumbu vertikal.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Penjualan)) +
# Menghasilkan fungsi distribusi kumulatif empiris dalam bentuk garis bertangga.
  stat_ecdf(geom = "step", color = "darkblue", linewidth = 1) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Distribusi Kumulatif Empiris Nilai Penjualan per Transaksi (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Penjualan (Rp)",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Proporsi Kumulatif"
  )


# ------------------------------------------------------------
# 12. DENSITY PLOT PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 12 | TUJUAN: Membandingkan bentuk distribusi penjualan antarjenis produk.
# PETUNJUK MODIFIKASI:
#   1. Pilih nilai alpha antara 0 dan 1 agar area antarkurva masih dapat dibaca.
#   2. Tentukan ketebalan garis kurva dengan bilangan positif.
#   3. Ganti judul dan amati kurva yang banyak bertumpang tindih.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memasukkan seluruh catatan transaksi UMKM.
  data_umkm,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = Penjualan, color = Produk, fill = Produk)
) +
# Membandingkan beberapa kurva distribusi; atur transparansi dan tebal garis.
  geom_density(alpha = 0.3, linewidth = 1) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Perbandingan Kepadatan Penjualan antarkategori Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Penjualan (Rp)",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Kepadatan",
# Mengatur warna atau judul legenda warna sesuai konteks fungsi yang memakainya.
    color = "Produk",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Produk"
  )


# ============================================================
# BAGIAN 5. VISUALISASI HUBUNGAN ANTARVARIABEL
# ============================================================

# ------------------------------------------------------------
# 13. SCATTER PLOT: JUMLAH DAN PENJUALAN
# ------------------------------------------------------------
#
# LATIHAN 13 | TUJUAN: Memeriksa pola antara kuantitas unit dan nilai rupiah penjualan.
# PETUNJUK MODIFIKASI:
#   1. Atur transparansi titik antara 0 dan 1.
#   2. Pilih ukuran titik, misalnya 1 sampai 4, serta warnanya.
#   3. Ganti judul dan hindari kesimpulan sebab-akibat yang tidak didukung grafik.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Jumlah, y = Penjualan)) +
# Menempatkan tiap transaksi sebagai satu titik dengan pengaturan visual mandiri.
  geom_point(alpha = 0.5, size = 2, color = "steelblue") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Pola Hubungan Jumlah Unit dan Nilai Penjualan per Transaksi (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Jumlah Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 14. SCATTER PLOT DENGAN GARIS REGRESI
# ------------------------------------------------------------
#
# LATIHAN 14 | TUJUAN: Melihat hubungan kuantitas penjualan dengan garis regresi linear.
# PETUNJUK MODIFIKASI:
#   1. Atur transparansi titik.
#   2. Pilih TRUE atau FALSE untuk menampilkan pita kepercayaan regresi.
#   3. Pilih warna dan ketebalan garis regresi, lalu tuliskan judul baru.
# CATATAN: Penjualan = Jumlah * Harga. Regresi di sini menjelaskan pola data
# simulasi dan tidak menunjukkan hubungan kausal yang diuji secara independen.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Jumlah, y = Penjualan)) +
# Menampilkan titik dengan transparansi yang diisi mahasiswa.
  geom_point(alpha = 0.4) +
# Mengestimasi garis regresi linear; se mengontrol pita ketidakpastian garis.
  geom_smooth(method = "lm", se = TRUE, color = "red", linewidth = 1) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Garis Regresi Linear Jumlah Unit terhadap Penjualan (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Jumlah Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 15. BUBBLE CHART: JUMLAH, HARGA, DAN PENJUALAN
# ------------------------------------------------------------
#
# LATIHAN 15 | TUJUAN: Menampilkan tiga variabel sekaligus dengan posisi dan ukuran gelembung.
# PETUNJUK MODIFIKASI:
#   1. Atur transparansi titik.
#   2. Isi batas bawah dan atas ukuran gelembung (misalnya 2 dan 12; bawah lebih kecil).
#   3. Ubah judul dan nama legenda ukuran gelembung.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memasukkan seluruh catatan transaksi UMKM.
  data_umkm,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = Jumlah,
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = Harga,
# Menghubungkan ukuran elemen grafis dengan nilai variabel.
    size = Penjualan,
# Menghubungkan warna dengan kategori atau menentukan warna secara langsung.
    color = Produk
  )
) +
# Menampilkan titik dengan transparansi yang diisi mahasiswa.
  geom_point(alpha = 0.6) +
# ISI SENDIRI: menentukan rentang ukuran gelembung terkecil dan terbesar.
  scale_size_continuous(range = c(2, 12)) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Jumlah Unit, Harga, dan Penjualan Menurut Kategori Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Jumlah Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Harga (Rp)",
# Memberi judul legenda untuk ukuran gelembung.
    size = "Nilai Penjualan (Rp)",
# Mengatur warna atau judul legenda warna sesuai konteks fungsi yang memakainya.
    color = "Produk"
  )


# ------------------------------------------------------------
# 16. CORRELATION HEATMAP: KORELASI VARIABEL NUMERIK
# ------------------------------------------------------------
#
# LATIHAN 16 | TUJUAN: Menyajikan kekuatan dan arah korelasi di antara tiga variabel numerik.
# PETUNJUK MODIFIKASI:
#   1. Pilih warna batas petak dan ukuran angka koefisien korelasi.
#   2. Pilih dua warna ujung skala negatif dan positif yang dapat dibedakan.
#   3. Ganti judul dan jelaskan mengapa korelasi bukan bukti kausalitas.
# CATATAN: Penjualan dihitung dari Jumlah dan Harga. Korelasi dengan
# Penjualan sebagian mencerminkan hubungan matematis pada konstruksi data.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuat dataset berisi hanya kolom-kolom bernilai numerik.
data_numerik <- data_umkm %>%
# Memilih subset kolom yang relevan.
  select(Jumlah, Harga, Penjualan)

# Menghasilkan matriks korelasi Pearson untuk tiga kolom numerik.
matriks_korelasi <- cor(data_numerik)

# Mengubah matriks korelasi menjadi tabel panjang untuk heatmap.
data_korelasi <- as.data.frame(
# Mengubah matriks korelasi menjadi format tabular berlabel.
  as.table(matriks_korelasi)
)

# Mengubah nama kolom untuk digunakan pada estetika heatmap.
colnames(data_korelasi) <- c(
# Memberi nama dua dimensi pasangan variabel pada tabel korelasi.
  "Variabel1", "Variabel2", "Korelasi"
)

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
  data_korelasi,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = Variabel1, y = Variabel2, fill = Korelasi)
) +
# Membuat petak heatmap dengan warna garis tepi pilihan mahasiswa.
  geom_tile(color = "white") +
# Menambahkan label numerik yang ditulis di atas bidang grafik.
  geom_text(aes(label = round(Korelasi, 2)), size = 4) +
# Memakai gradasi tiga warna untuk koefisien korelasi negatif hingga positif.
  scale_fill_gradient2(
# ISI SENDIRI: tentukan warna ujung bawah skala gradasi.
    low = "steelblue",
# Menetapkan warna tengah gradasi, umumnya untuk nilai korelasi nol.
    mid = "white",
# ISI SENDIRI: tentukan warna ujung atas skala gradasi.
    high = "firebrick",
# Menetapkan titik pusat pada skala warna korelasi.
    midpoint = 0,
# Membatasi rentang skala warna sesuai koefisien korelasi (-1 sampai 1).
    limits = c(-1, 1)
  ) +
# Menjaga skala sumbu x dan y sama sehingga petak heatmap tidak terdistorsi.
  coord_equal() +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Matriks Korelasi Jumlah, Harga, dan Penjualan (Data Simulasi)",
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = NULL,
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = NULL,
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Korelasi"
  )


# ------------------------------------------------------------
# 17. PAIR PLOT: PASANGAN VARIABEL NUMERIK
# ------------------------------------------------------------
#
# LATIHAN 17 | TUJUAN: Menyajikan matriks diagram pencar untuk semua pasangan variabel numerik.
# PETUNJUK MODIFIKASI:
#   1. Pilih simbol titik pch berupa angka 0 sampai 25.
#   2. Pilih warna titik serta ukuran relatif cex, misalnya 0,6 sampai 1,5.
#   3. Ganti judul dan amati perbedaan pola setiap pasangan variabel.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menghasilkan matriks diagram pencar menggunakan fungsi dasar R.
pairs(
# Memakai tabel Jumlah, Harga, dan Penjualan untuk perhitungan.
  data_numerik,
# ISI SENDIRI: tetapkan judul grafik base R pada argumen main.
  main = "Matriks Diagram Pencar Jumlah, Harga, dan Penjualan (Data Simulasi)",
# ISI SENDIRI: pilih kode bentuk simbol titik 0 sampai 25.
  pch = 19,
# ISI SENDIRI: isi warna titik atau kombinasi warna titik-panah.
  col = "steelblue",
# ISI SENDIRI: isi pengali ukuran titik dan/atau label.
  cex = 0.8
)


# ============================================================
# BAGIAN 6. VISUALISASI TIME SERIES
# ============================================================

# ------------------------------------------------------------
# 18. LINE CHART: PENJUALAN HARIAN
# ------------------------------------------------------------
#
# LATIHAN 18 | TUJUAN: Melihat naik-turunnya penjualan transaksi dari hari ke hari.
# PETUNJUK MODIFIKASI:
#   1. Pilih warna garis dan ketebalannya (bilangan positif).
#   2. Ganti judul sesuai periode pengamatan 2025.
#   3. Amati apakah fluktuasi merupakan nilai transaksi individual atau total harian.
# CATATAN: dataset berisi satu baris transaksi per tanggal. Grafik garis
# menunjukkan nilai transaksi tersebut, bukan agregat beberapa transaksi.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Tanggal, y = Penjualan)) +
# Menghubungkan nilai menurut urutan sumbu x; atur warna dan tebal garis.
  geom_line(color = "darkblue", linewidth = 0.6) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Nilai Penjualan Transaksi Harian Sepanjang Tahun 2025 (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Tanggal",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 19. LINE CHART DENGAN RATA-RATA BERGERAK 7 HARI
# ------------------------------------------------------------
#
# LATIHAN 19 | TUJUAN: Membandingkan penjualan harian dengan rata-rata bergerak tujuh hari.
# PETUNJUK MODIFIKASI:
#   1. Atur transparansi garis data harian antara 0 dan 1.
#   2. Pilih warna dan ketebalan garis rata-rata bergerak.
#   3. Ganti judul dan amati mengapa enam hari pertama belum memiliki moving average.
# CATATAN: enam tanggal pertama menghasilkan NA pada rata-rata tujuh hari
# karena belum tersedia tujuh pengamatan untuk jendela awal.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menyimpan hasil pengolahan data ke objek R agar dapat dipakai pada grafik.
data_waktu <- data_umkm %>%
# Mengurutkan baris berdasarkan variabel waktu.
  arrange(Tanggal) %>%
# Menambahkan beberapa kolom turunan ke dataset.
  mutate(
# Membuat kolom rata-rata bergerak tujuh hari untuk meredam fluktuasi.
    Rata_Rata_7_Hari = as.numeric(
# Menggunakan filter runtun waktu dari paket stats; bukan dplyr::filter().
      stats::filter(
# Memasukkan runtun nilai Penjualan sebagai data yang dihaluskan.
        Penjualan,
# Memberi bobot sama, 1/7, untuk setiap nilai dalam jendela tujuh hari.
        filter = rep(1 / 7, 7),
# Memakai data saat ini dan enam hari sebelumnya (bukan masa depan).
        sides = 1
      )
    )
  )

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_waktu, aes(x = Tanggal)) +
# Menambahkan lapisan geometri sesuai jenis visualisasi yang dipilih.
  geom_line(
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
    aes(y = Penjualan),
# ISI SENDIRI: ganti penanda sesuai fungsi parameter pada baris ini.
    alpha = 0.4
  ) +
# Menambahkan lapisan geometri sesuai jenis visualisasi yang dipilih.
  geom_line(
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
    aes(y = Rata_Rata_7_Hari),
# Mengatur warna atau judul legenda warna sesuai konteks fungsi yang memakainya.
    color = "red",
# ISI SENDIRI: ganti penanda sesuai fungsi parameter pada baris ini.
    linewidth = 1
  ) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Penjualan Harian dan Rata-Rata Bergerak 7 Hari pada 2025 (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Tanggal",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 20. LINE CHART: TOTAL PENJUALAN BULANAN
# ------------------------------------------------------------
#
# LATIHAN 20 | TUJUAN: Mengamati perubahan total rupiah penjualan antarbulan pada 2025.
# PETUNJUK MODIFIKASI:
#   1. Pilih warna garis yang berbeda dari warna titik.
#   2. Tentukan ukuran titik di setiap bulan (bilangan positif).
#   3. Buat judul baru dan identifikasi bulan dengan total penjualan tertinggi.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menyimpan hasil pengolahan data ke objek R agar dapat dipakai pada grafik.
penjualan_bulanan <- data_umkm %>%
# Mengelompokkan baris data sebelum menghitung statistik tiap kelompok.
  group_by(Bulan) %>%
# Menghitung statistik ringkas menjadi satu baris per kelompok.
  summarise(
# Menjumlahkan nilai penjualan untuk setiap kategori/periode kelompok.
    Total_Penjualan = sum(Penjualan),
# Menghapus status pengelompokan setelah proses peringkasan.
    .groups = "drop"
  ) %>%
# Mengurutkan baris berdasarkan variabel waktu.
  arrange(Bulan)

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
  penjualan_bulanan,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = as.Date(paste0(Bulan, "-01")),
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = Total_Penjualan
  )
) +
# Menghubungkan total antarbulan dengan warna garis pilihan mahasiswa.
  geom_line(color = "steelblue") +
# Menandai tiap bulan dengan titik; ukuran dan warna dapat dipilih.
  geom_point(size = 3, color = "firebrick") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Total Penjualan Bulanan UMKM Sepanjang 2025 (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Bulan",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Total Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 21. BOXPLOT: SEBARAN PENJUALAN PER BULAN KALENDER
# ------------------------------------------------------------
#
# LATIHAN 21 | TUJUAN: Membandingkan sebaran nilai transaksi pada masing-masing bulan kalender.
# PETUNJUK MODIFIKASI:
#   1. Tentukan warna kotak dan lebar boxplot.
#   2. Ganti judul dan perhatikan median setiap bulan.
#   3. Jelaskan perbedaan grafik ini dari total penjualan bulanan.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
# Memasukkan seluruh catatan transaksi UMKM.
  data_umkm,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = Nama_Bulan, y = Penjualan)
) +
# Menampilkan distribusi per bulan; isi warna dan lebar kotak.
  geom_boxplot(fill = "lightblue", width = 0.7) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Sebaran Nilai Transaksi pada Setiap Bulan Kalender 2025 (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Bulan",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  )


# ============================================================
# BAGIAN 7. VISUALISASI MULTIVARIAT
# ============================================================

# ------------------------------------------------------------
# 22. FACET PLOT: JUMLAH DAN PENJUALAN PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 22 | TUJUAN: Membandingkan hubungan kuantitas dan penjualan untuk masing-masing kategori.
# PETUNJUK MODIFIKASI:
#   1. Pilih transparansi dan ukuran titik.
#   2. Tentukan jumlah kolom panel (misalnya 2 atau 4).
#   3. Ganti judul, kemudian bandingkan pola antarpanel.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(data_umkm, aes(x = Jumlah, y = Penjualan)) +
# Mengatur transparansi dan ukuran titik pengamatan.
  geom_point(alpha = 0.5, size = 1.5) +
# Memisahkan grafik menjadi panel berdasarkan Produk; ncol menentukan kolom panel.
  facet_wrap(~ Produk, ncol = 2) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Hubungan Jumlah Unit dan Penjualan pada Setiap Kategori Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Jumlah Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 23. HEATMAP: PENJUALAN PER WILAYAH DAN PRODUK
# ------------------------------------------------------------
#
# LATIHAN 23 | TUJUAN: Membandingkan total penjualan menurut kombinasi wilayah dan produk.
# PETUNJUK MODIFIKASI:
#   1. Tentukan warna garis batas antarkotak dan ukuran teks angka.
#   2. Pilih jumlah angka di belakang koma pada label juta rupiah, misalnya 0, 1, atau 2.
#   3. Ganti judul dan identifikasi pasangan wilayah-produk dengan penjualan tertinggi.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menyimpan hasil pengolahan data ke objek R agar dapat dipakai pada grafik.
ringkasan_heatmap <- data_umkm %>%
# Mengelompokkan baris data sebelum menghitung statistik tiap kelompok.
  group_by(Wilayah, Produk) %>%
# Menghitung statistik ringkas menjadi satu baris per kelompok.
  summarise(
# Menjumlahkan nilai penjualan untuk setiap kategori/periode kelompok.
    Total_Penjualan = sum(Penjualan),
# Menghapus status pengelompokan setelah proses peringkasan.
    .groups = "drop"
  )

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
  ringkasan_heatmap,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(x = Produk, y = Wilayah, fill = Total_Penjualan)
) +
# Membuat petak heatmap dengan warna garis tepi pilihan mahasiswa.
  geom_tile(color = "white") +
# Menambahkan label numerik yang ditulis di atas bidang grafik.
  geom_text(
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
    aes(label = round(Total_Penjualan / 1000000, 1)),
# Menghubungkan ukuran elemen grafis dengan nilai variabel.
    size = 5
  ) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Total Penjualan Menurut Kombinasi Wilayah dan Produk (Data Simulasi 2025)",
# Menjelaskan bahwa angka pada setiap petak dinyatakan dalam juta rupiah.
    subtitle = "Label dalam juta rupiah",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Wilayah",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Penjualan (Rp)"
  )


# ------------------------------------------------------------
# 24. RADAR CHART: PERBANDINGAN KINERJA PRODUK
# ------------------------------------------------------------
#
# LATIHAN 24 | TUJUAN: Membandingkan tiga indikator kinerja yang telah dinormalisasi secara relatif.
# PETUNJUK MODIFIKASI:
#   1. Tentukan transparansi bidang poligon antara 0 dan 1.
#   2. Tentukan ketebalan garis serta ukuran titik.
#   3. Ganti judul dan jelaskan bahwa skor adalah relatif terhadap maksimum sampel.
# CATATAN: normalisasi maksimum=100 bersifat relatif antarkategori pada
# dataset ini, bukan ukuran kinerja UMKM yang sudah tervalidasi.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menyimpan hasil pengolahan data ke objek R agar dapat dipakai pada grafik.
data_radar <- data_umkm %>%
# Mengelompokkan baris data sebelum menghitung statistik tiap kelompok.
  group_by(Produk) %>%
# Menghitung statistik ringkas menjadi satu baris per kelompok.
  summarise(
# Menjumlahkan nilai penjualan untuk setiap kategori/periode kelompok.
    Total_Penjualan = sum(Penjualan),
# Menghitung banyaknya transaksi dalam setiap kategori.
    Jumlah_Transaksi = n(),
# Menghitung rerata nominal penjualan tiap transaksi per kategori.
    Rata_Rata_Transaksi = mean(Penjualan),
# Menghapus status pengelompokan setelah proses peringkasan.
    .groups = "drop"
  ) %>%
# Menambahkan beberapa kolom turunan ke dataset.
  mutate(
# Menormalkan indikator menjadi persentase terhadap nilai maksimum.
    Skor_Penjualan =
# Membagi total penjualan oleh total maksimum lalu mengalikan dengan 100.
      Total_Penjualan / max(Total_Penjualan) * 100,
# Menormalkan indikator menjadi persentase terhadap nilai maksimum.
    Skor_Frekuensi =
# Mengubah frekuensi transaksi menjadi skor relatif dengan maksimum 100.
      Jumlah_Transaksi / max(Jumlah_Transaksi) * 100,
# Menormalkan indikator menjadi persentase terhadap nilai maksimum.
    Skor_Rata_Rata =
# Mengubah rata-rata transaksi menjadi skor relatif dengan maksimum 100.
      Rata_Rata_Transaksi / max(Rata_Rata_Transaksi) * 100
  ) %>%
# Memilih subset kolom yang relevan.
  select(
    Produk,
# Menormalkan indikator menjadi persentase terhadap nilai maksimum.
    Skor_Penjualan,
# Menormalkan indikator menjadi persentase terhadap nilai maksimum.
    Skor_Frekuensi,
# Menormalkan indikator menjadi persentase terhadap nilai maksimum.
    Skor_Rata_Rata
  ) %>%
# Mengubah beberapa kolom skor menjadi pasangan indikator dan nilai.
  pivot_longer(
# Menentukan kolom yang akan dipanjangkan; -Produk berarti selain Produk.
    cols = -Produk,
# Menetapkan nama kolom hasil yang berisi nama indikator.
    names_to = "Indikator",
# Menetapkan nama kolom hasil yang berisi angka skor.
    values_to = "Skor"
  )

# Membuka konstruksi grafik ggplot berdasarkan data dan pemetaan estetika.
ggplot(
  data_radar,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = Indikator,
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = Skor,
# Menghubungkan seluruh titik indikator milik kategori produk yang sama.
    group = Produk,
# Menghubungkan warna dengan kategori atau menentukan warna secara langsung.
    color = Produk,
# Menghubungkan warna isi dengan kategori atau nilai variabel.
    fill = Produk
  )
) +
# Membentuk bidang poligon dengan transparansi yang dipilih.
  geom_polygon(alpha = 0.25) +
# Menghubungkan nilai antarindikator; tentukan ketebalan garis.
  geom_line(linewidth = 1) +
# Memberi titik pada posisi nilai indikator; tentukan ukuran titik.
  geom_point(size = 2.5) +
# Mengubah koordinat kartesius menjadi polar agar grafik menyerupai radar.
  coord_polar() +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Profil Relatif Kinerja Produk: Penjualan, Frekuensi, dan Rata-Rata Transaksi (Data Simulasi)",
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = NULL,
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Skor Relatif (0-100)",
# Mengatur warna atau judul legenda warna sesuai konteks fungsi yang memakainya.
    color = "Produk",
# Memberi judul legenda untuk warna isian yang mewakili kategori.
    fill = "Produk"
  )


# ------------------------------------------------------------
# 25. PCA BIPLOT: REDUKSI DIMENSI VARIABEL NUMERIK
# ------------------------------------------------------------
#
# LATIHAN 25 | TUJUAN: Memperkenalkan reduksi dimensi dengan komponen utama pada variabel numerik.
# PETUNJUK MODIFIKASI:
#   1. Pilih dua warna berbeda untuk titik observasi dan panah variabel.
#   2. Atur ukuran relatif label/elemen plot dengan cex positif.
#   3. Ganti judul dan baca ringkasan proporsi keragaman dari summary(hasil_pca).
# CATATAN: PCA memakai Harga, Jumlah, dan Penjualan yang merupakan hasil
# perkalian keduanya. Jelaskan keterbatasan interpretasi ini saat diskusi.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Menghitung komponen utama berdasarkan variabel numerik.
hasil_pca <- prcomp(
# Memakai tabel Jumlah, Harga, dan Penjualan untuk perhitungan.
  data_numerik,
# Mengurangi tiap variabel dengan rata-ratanya.
  center = TRUE,
# Membagi setiap variabel dengan simpangan bakunya (standardisasi).
  scale. = TRUE
)

# Menampilkan objek hasil PCA dalam bentuk biplot.
biplot(
  hasil_pca,
# ISI SENDIRI: tetapkan judul grafik base R pada argumen main.
  main = "Biplot PCA Jumlah, Harga, dan Penjualan (Data Simulasi)",
# ISI SENDIRI: isi warna titik atau kombinasi warna titik-panah.
  col = c("steelblue", "firebrick"),
# ISI SENDIRI: isi pengali ukuran titik dan/atau label.
  cex = 0.8
)

# Proporsi variasi yang dijelaskan
# Mencetak kontribusi keragaman masing-masing komponen utama.
summary(hasil_pca)


# ============================================================
# BAGIAN 8. KUSTOMISASI GRAFIK
# ============================================================

# ------------------------------------------------------------
# 26. GRAFIK PUBLIKASI: TOTAL PENJUALAN PER PRODUK
# ------------------------------------------------------------
#
# LATIHAN 26 | TUJUAN: Membuat visualisasi formal dan menyimpannya sebagai file gambar resolusi tinggi.
# PETUNJUK MODIFIKASI:
#   1. Tentukan warna dan lebar batang.
#   2. Isi judul, subjudul, keterangan sumber, ukuran dasar huruf, dan ukuran judul.
#   3. Masukkan nama berkas PNG yang unik serta lebar, tinggi, dan dpi penyimpanan.
# CATATAN: ggsave() menyimpan ke working directory jika nama berkas tidak
# memuat jalur folder. Periksa getwd() untuk menemukan gambar hasil.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Membangun dan menyimpan rancangan grafik akhir dalam objek grafik_final.
grafik_final <- ggplot(
# Memakai ringkasan total penjualan per kategori produk.
  ringkasan_produk,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = reorder(Produk, Total_Penjualan),
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = Total_Penjualan
  )
) +
# Memvisualisasikan total penjualan yang sudah dihitung; isi warna dan lebar batang.
  geom_col(fill = "steelblue", width = 0.6) +
# Menukar orientasi sumbu sehingga grafik batang menjadi horizontal.
  coord_flip() +
# Mengatur bagaimana angka pada sumbu y ditampilkan.
  scale_y_continuous(
# Mengatur bagaimana angka disajikan sebagai teks pada sumbu.
    labels = function(x) {
# Menyambungkan beberapa potongan teks tanpa pemisah tambahan.
      paste0(
# Mencantumkan teks/label atau nama kolom dalam fungsi terkait.
        "Rp ",
# Mengatur simbol ribuan dan desimal agar sesuai notasi rupiah Indonesia.
        format(
          x,
# Menggunakan titik sebagai pemisah ribuan.
          big.mark = ".",
# Menggunakan koma sebagai tanda desimal.
          decimal.mark = ",",
# Menonaktifkan notasi ilmiah pada label angka.
          scientific = FALSE
        )
      )
    }
  ) +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Total Penjualan UMKM Menurut Kategori Produk",
# ISI SENDIRI: tuliskan subjudul yang menunjukkan periode dan sumber data simulasi.
    subtitle = "Periode Januari-Desember 2025; data simulasi penjualan UMKM",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Kategori Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Total Penjualan",
# ISI SENDIRI: masukkan keterangan sumber data, misalnya menyebut simulasi.
    caption = "Sumber: data simulasi (bukan data empiris UMKM)"
  ) +
# Menentukan tema minimal dan ukuran huruf dasar pilihan mahasiswa.
  theme_minimal(base_size = 13) +
# Menambahkan perubahan tema pada elemen teks dan/atau legenda.
  theme(
# Membuat judul lebih tebal dan mengatur ukuran hurufnya.
    plot.title = element_text(face = "bold", size = 16),
# Mengubah gaya tulisan pada judul sumbu.
    axis.title = element_text(face = "bold")
  )

# Menampilkan grafik publikasi yang tersimpan sebagai objek R.
print(grafik_final)

# Menyimpan grafik dalam resolusi tinggi
# Menyimpan objek grafik menjadi berkas gambar di direktori kerja.
ggsave(
# Masukkan nama berkas PNG yang unik, tanpa menghapus akhiran .png.
  filename = "Grafik_Total_Penjualan_Produk_250907502003.png",
# Menetapkan grafik_final sebagai grafik yang disimpan.
  plot = grafik_final,
# Mengatur lebar keluaran dalam satuan inci.
  width = 8,
# Mengatur tinggi keluaran dalam satuan inci.
  height = 5,
# Menetapkan resolusi gambar dalam titik per inci.
  dpi = 300
)


# ============================================================
# BAGIAN 9. VISUALISASI INTERAKTIF DENGAN PLOTLY
# ============================================================

# ------------------------------------------------------------
# 27. INTERACTIVE SCATTER PLOT: PENJUALAN UMKM
# ------------------------------------------------------------
#
# LATIHAN 27 | TUJUAN: Membuat scatter plot interaktif dengan informasi yang muncul saat diarahkan kursor.
# PETUNJUK MODIFIKASI:
#   1. Atur transparansi dan ukuran titik.
#   2. Pilih palet warna kategorik yang sesuai dan tulis judul baru.
#   3. Jalankan ggplotly(), arahkan kursor ke titik, dan pelajari isi tooltip.
# CATATAN: bagian <br> pada tooltip adalah pemisah baris yang diterjemahkan
# oleh Plotly; pertahankan agar informasi mudah dibaca.
#   Semua penanda ISI_SENDIRI dalam latihan ini WAJIB diganti sebelum dijalankan.
#

# Memulai objek grafik yang akan dikonversi menjadi grafik interaktif.
grafik_interaktif <- ggplot(
# Memasukkan seluruh catatan transaksi UMKM.
  data_umkm,
# Memetakan variabel dataset ke sumbu, warna, ukuran, atau tooltip.
  aes(
# Menentukan variabel/parameter untuk sumbu horizontal atau pembagian kategori.
    x = Jumlah,
# Menentukan variabel/parameter untuk sumbu vertikal.
    y = Penjualan,
# Menghubungkan warna dengan kategori atau menentukan warna secara langsung.
    color = Produk,
# Menggabungkan teks dan nilai variabel untuk isi tooltip interaktif.
    text = paste0(
# Menyusun baris informasi tooltip; <br> berarti pindah baris pada tampilan HTML.
      "Tanggal: ", Tanggal,
# Menyusun baris informasi tooltip; <br> berarti pindah baris pada tampilan HTML.
      "<br>Produk: ", Produk,
# Menyusun baris informasi tooltip; <br> berarti pindah baris pada tampilan HTML.
      "<br>Jumlah: ", Jumlah,
# Menyusun baris informasi tooltip; <br> berarti pindah baris pada tampilan HTML.
      "<br>Harga: ", Harga,
# Menyusun baris informasi tooltip; <br> berarti pindah baris pada tampilan HTML.
      "<br>Penjualan: ", Penjualan
    )
  )
) +
# Mengatur transparansi dan ukuran titik pengamatan.
  geom_point(alpha = 0.7, size = 2.5) +
# ISI SENDIRI: gunakan nama palet RColorBrewer yang valid untuk kategori.
  scale_color_brewer(palette = "Dark2") +
# Menetapkan judul grafik dan keterangan sumbu atau legenda.
  labs(
# ISI SENDIRI: buat judul grafik dengan kalimat informatif; gunakan tanda kutip.
    title = "Sebaran Penjualan Interaktif Menurut Jumlah Unit dan Produk (Data Simulasi)",
# Memberi nama sumbu x pada grafik melalui argumen labs().
    x = "Jumlah Produk",
# Memberi nama sumbu y pada grafik melalui argumen labs().
    y = "Penjualan (Rp)",
# Mengatur warna atau judul legenda warna sesuai konteks fungsi yang memakainya.
    color = "Produk"
  )

# Mengonversi grafik ggplot menjadi plotly interaktif.
ggplotly(
# Menentukan objek ggplot yang akan dikonversi.
  grafik_interaktif,
# Menampilkan isi estetika text ketika kursor diarahkan ke titik.
  tooltip = "text"
)


# ============================================================
# SELESAI
# ============================================================

# Mencetak pesan penanda akhir; pesan ini bukan bukti bahwa isian sudah benar.
cat("Seluruh skrip visualisasi data selesai dijalankan.\n")

# ---------------------------------------------------------------------------
# TUGAS REFLEKSI SETELAH LATIHAN (dijawab pada laporan, bukan diubah dalam R)
# 1. Pilih tiga grafik yang sesuai untuk membandingkan kategori. Mengapa?
# 2. Apa perbedaan bar chart, histogram, dan boxplot berdasarkan jenis datanya?
# 3. Apa keterbatasan scatter plot antara Jumlah dan Penjualan pada data ini?
# 4. Jelaskan perbedaan penjualan nominal bulanan dan distribusi harian bulanan.
# 5. Tunjukkan hasil grafik 26 (PNG) dan satu tangkapan grafik interaktif 27.
# 6. Sebutkan dua keputusan bisnis yang mungkin didukung grafik, dengan
#    memperjelas bahwa semua temuan di sini hanya berasal dari data simulasi.
# ---------------------------------------------------------------------------
