package com.example.datn.repository;

import com.example.datn.entity.LichSuGiaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface LichSuGiaRepository extends JpaRepository<LichSuGiaEntity, Long> {

    /** Lịch sử giá mọi biến thể của 1 sản phẩm, mới nhất trước. Trả [LichSuGia, maChiTiet, tenMau, tenKichThuoc]. */
    @Query("""
       SELECT l, c.maChiTiet, c.mauSac.tenMau, c.kichThuoc.tenKichThuoc
       FROM LichSuGiaEntity l, SanPhamChiTietEntity c
       WHERE c.id = l.chiTietSanPhamId AND c.sanPham.id = :sanPhamId
       ORDER BY l.ngayThayDoi DESC, l.id DESC
       """)
    List<Object[]> theoSanPham(@Param("sanPhamId") Long sanPhamId);
}
