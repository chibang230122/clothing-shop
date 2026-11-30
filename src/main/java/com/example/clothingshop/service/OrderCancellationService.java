package com.example.clothingshop.service;

import com.example.clothingshop.entity.OrderItem;
import com.example.clothingshop.entity.ProductVariant;
import com.example.clothingshop.entity.ShopOrder;
import com.example.clothingshop.entity.Voucher;
import com.example.clothingshop.repository.OrderItemRepository;
import com.example.clothingshop.repository.VoucherRepository;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import jakarta.persistence.PersistenceContext;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class OrderCancellationService {

    private final OrderItemRepository orderItemRepository;
    private final VoucherRepository voucherRepository;

    @PersistenceContext
    private EntityManager entityManager;

    public OrderCancellationService(
            OrderItemRepository orderItemRepository,
            VoucherRepository voucherRepository) {
        this.orderItemRepository = orderItemRepository;
        this.voucherRepository = voucherRepository;
    }

    @Transactional
    public void cancelOrder(Long orderId, String email) {

        ShopOrder order = entityManager.find(
                ShopOrder.class,
                orderId,
                LockModeType.PESSIMISTIC_WRITE
        );

        if (order == null ||
                !order.getUser().getEmail().equalsIgnoreCase(email)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Không tìm thấy đơn hàng"
            );
        }

        if (!"PENDING".equals(order.getOrderStatus())) {
            throw new IllegalStateException(
                    "Chỉ được hủy đơn hàng đang chờ xác nhận"
            );
        }

        List<OrderItem> orderItems =
                orderItemRepository.findByShopOrder_OrderId(orderId);

        for (OrderItem item : orderItems) {

            ProductVariant variant = entityManager.find(
                    ProductVariant.class,
                    item.getProductVariant().getVariantId(),
                    LockModeType.PESSIMISTIC_WRITE
            );

            if (variant == null) {
                throw new IllegalStateException(
                        "Không tìm thấy biến thể sản phẩm"
                );
            }

            int before = variant.getStockQuantity();
            int after = before + item.getQuantity();
            variant.setStockQuantity(after);
            entityManager.persist(new com.example.clothingshop.entity.StockTransaction(
                    variant, "RETURN", item.getQuantity(), before, after,
                    order.getOrderCode(), "Hoàn kho do khách hủy đơn", order.getUser()));
        }

        // Hoàn trả lại 1 lượt sử dụng Voucher nếu đơn hàng có áp dụng mã giảm giá
        if (order.getVoucherCode() != null && !order.getVoucherCode().isBlank()) {
            voucherRepository.findByCodeIgnoreCase(order.getVoucherCode().trim())
                    .ifPresent(v -> {
                        Voucher lockedVoucher = entityManager.find(
                                Voucher.class,
                                v.getVoucherId(),
                                LockModeType.PESSIMISTIC_WRITE
                        );
                        if (lockedVoucher != null) {
                            int currentQty = lockedVoucher.getQuantity() != null
                                    ? lockedVoucher.getQuantity() : 0;
                            lockedVoucher.setQuantity(currentQty + 1);
                        }
                    });
        }

        order.setOrderStatus("CANCELLED");
    }
}