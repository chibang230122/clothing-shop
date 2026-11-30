package com.example.clothingshop.service;

import com.example.clothingshop.entity.Voucher;
import com.example.clothingshop.repository.ShopOrderRepository;
import com.example.clothingshop.repository.VoucherRepository;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;

@Service
public class VoucherService {

    private final VoucherRepository voucherRepository;
    private final ShopOrderRepository shopOrderRepository;

    public VoucherService(VoucherRepository voucherRepository,
                          ShopOrderRepository shopOrderRepository) {
        this.voucherRepository = voucherRepository;
        this.shopOrderRepository = shopOrderRepository;
    }

    public record VoucherResult(
            boolean valid,
            String code,
            BigDecimal discountAmount,
            BigDecimal finalTotal,
            String message
    ) {}

    // Dùng cho Thymeleaf kiểm tra nhanh xem tài khoản hiện tại đã dùng mã này chưa
    public boolean isUsedByUser(String code, String userEmail) {
        if (code == null || code.isBlank() || userEmail == null || userEmail.isBlank()) {
            return false;
        }
        return shopOrderRepository.hasUsedVoucher(userEmail.trim(), code.trim());
    }

    // Giữ lại hàm 2 tham số để tương thích các chỗ gọi cũ
    public VoucherResult evaluate(String rawCode, BigDecimal subTotal) {
        return evaluate(rawCode, subTotal, null);
    }

    // Hàm 3 tham số: kiểm tra thêm điều kiện mỗi tài khoản chỉ dùng mã này 1 lần
    public VoucherResult evaluate(String rawCode, BigDecimal subTotal, String userEmail) {
        BigDecimal safeSubTotal = subTotal != null ? subTotal : BigDecimal.ZERO;
        if (rawCode == null || rawCode.trim().isEmpty()) {
            return null;
        }

        String cleanCode = rawCode.trim().toUpperCase();

        if (userEmail != null && !userEmail.isBlank()
                && shopOrderRepository.hasUsedVoucher(userEmail.trim(), cleanCode)) {
            return new VoucherResult(false, cleanCode, BigDecimal.ZERO, safeSubTotal,
                    "Mỗi tài khoản chỉ được sử dụng mã giảm giá này 1 lần!");
        }

        Voucher v = voucherRepository.findByCodeIgnoreCase(cleanCode).orElse(null);
        LocalDateTime now = LocalDateTime.now();

        if (v == null || Boolean.FALSE.equals(v.getIsActive())) {
            return new VoucherResult(false, cleanCode, BigDecimal.ZERO, safeSubTotal,
                    "Mã giảm giá không tồn tại hoặc đã ngừng áp dụng.");
        }
        if (v.getStartDate() != null && now.isBefore(v.getStartDate())) {
            return new VoucherResult(false, cleanCode, BigDecimal.ZERO, safeSubTotal,
                    "Mã giảm giá chưa đến thời gian sử dụng.");
        }
        if (v.getEndDate() != null && now.isAfter(v.getEndDate())) {
            return new VoucherResult(false, cleanCode, BigDecimal.ZERO, safeSubTotal,
                    "Mã giảm giá đã hết hạn.");
        }
        if (v.getQuantity() == null || v.getQuantity() <= 0) {
            return new VoucherResult(false, cleanCode, BigDecimal.ZERO, safeSubTotal,
                    "Mã giảm giá đã hết lượt sử dụng.");
        }
        if (v.getMinOrderAmount() != null && safeSubTotal.compareTo(v.getMinOrderAmount()) < 0) {
            return new VoucherResult(false, cleanCode, BigDecimal.ZERO, safeSubTotal,
                    "Đơn hàng chưa đạt giá trị tối thiểu để dùng mã này.");
        }

        BigDecimal discount;
        if ("PERCENT".equalsIgnoreCase(v.getDiscountType())) {
            discount = safeSubTotal.multiply(v.getDiscountValue())
                    .divide(BigDecimal.valueOf(100), 0, RoundingMode.HALF_UP);
            if (v.getMaxDiscountAmount() != null && discount.compareTo(v.getMaxDiscountAmount()) > 0) {
                discount = v.getMaxDiscountAmount();
            }
        } else {
            discount = v.getDiscountValue();
        }

        if (discount.compareTo(safeSubTotal) > 0) {
            discount = safeSubTotal;
        }
        BigDecimal finalTotal = safeSubTotal.subtract(discount);

        return new VoucherResult(true, v.getCode(), discount, finalTotal,
                "Đã áp dụng mã " + v.getCode() + " thành công!");
    }
}