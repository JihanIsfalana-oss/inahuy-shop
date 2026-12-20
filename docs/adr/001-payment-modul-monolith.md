ADR-001: Modul payment di dalam monolith

Status: Accepted, menunggu persetujuan akhir tim
Tanggal: 2026-12-20
Lokasi usulan: docs/adr/001-payment-modul-monolith.md

Konteks
Tujuan proyek ada dua: portofolio dan toko yang berjalan untuk pelanggan nyata.
Target rilis stable dengan tahap beta undangan, dan belum ada tenggat tanggal.
Tim kecil dan trafik awal belum besar.
Rencana awal 20 servis dipangkas untuk rilis stable. Rencana penuh menjadi visi jangka panjang.
Payment punya webhook masuk dari pihak luar, kebutuhan idempotensi, dan rekonsiliasi.
Stack: Java 25, Spring Boot 4.2.x, MariaDB 10.11. Maven 4.0.0-rc-7 adalah RC dan risikonya sudah diterima.
Keputusan
Payment adalah modul di dalam aplikasi monolith, bukan servis terpisah.
Integrasi Midtrans berada di balik antarmuka PaymentGateway. Implementasi pertama adalah MidtransPaymentGateway.
Modul commerce memanggil payment hanya lewat antarmuka publik. Pelanggaran batas modul dicek dengan test arsitektur.
Perubahan status pesanan dan pengurangan kuota voucher berada dalam satu transaksi database.
Rute /api/payments/webhook dikecualikan dari filter sesi dan diautentikasi hanya dengan signature.
Status API Midtrans menjadi sumber kebenaran sebelum status pesanan berubah.
Alternatif yang dipertimbangkan
Servis payment terpisah. Webhook lewat gateway, memerlukan saga atau kompensasi, dan biaya operasional lebih tinggi. Tidak dipilih untuk tahap ini.
Pembayaran manual ke rekening pribadi. Ditolak. Dana tidak tercatat di agregator, pelacakan pajak sulit, dan risikonya jatuh ke pemilik secara pribadi.
Alasan pencabutan rencana pemecahan payment

Konfirmasi alasan berikut sebelum ADR disimpan. Alasan ini disusun dari diskusi dan belum tentu sesuai dengan pertimbangan Anda:

Tidak ada kebutuhan skala yang memisahkan payment dari katalog atau pesanan saat ini.
Operasional satu aplikasi lebih sederhana untuk satu orang.
Transaksi lintas data tetap sederhana dalam satu database.
Konsekuensi

Positif

Transaksi pesanan dan kuota berada dalam satu database, tanpa saga.
Test lebih mudah ditulis dan dijalankan.
Deployment dan debugging lebih sederhana.

Negatif

Batas modul bergantung pada disiplin dan test arsitektur, bukan pada batas jaringan.
Payment tidak bisa diskalakan atau di-deploy secara terpisah.
Satu kesalahan di modul payment bisa memengaruhi seluruh aplikasi.

Risiko yang harus dikelola

Webhook yang terkena filter sesi akan gagal diam-diam. Test wajib mencakup kasus ini.
Transisi status pesanan
Dari Ke Pemicu
PENDING_PAYMENT PAID notifikasi sukses, dikonfirmasi Status API
PENDING_PAYMENT CANCELLED atau EXPIRED cancel, expire, atau deny
PAID REFUND_PENDING lalu REFUNDED refund berhasil

Aturan yang tetap berlaku dari keputusan tim: pesanan PAID tidak bisa dibatalkan pelanggan, dan kuota voucher dikurangi saat PAID.

Status PAID tidak boleh mundur. Keputusan transisi berdasarkan status di database, bukan urutan kedatangan notifikasi.
