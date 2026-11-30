package com.example.clothingshop.service;

import com.example.clothingshop.dto.CheckoutForm;
import com.example.clothingshop.event.OrderPlacedEvent;
import com.example.clothingshop.entity.Cart;
import com.example.clothingshop.entity.CartItem;
import com.example.clothingshop.entity.OrderItem;
import com.example.clothingshop.entity.ProductVariant;
import com.example.clothingshop.entity.ShopOrder;
import com.example.clothingshop.entity.StockTransaction;
import com.example.clothingshop.entity.User;
import com.example.clothingshop.entity.Voucher;
import com.example.clothingshop.repository.CartItemRepository;
import com.example.clothingshop.repository.CartRepository;
import com.example.clothingshop.repository.OrderItemRepository;
import com.example.clothingshop.repository.ShopOrderRepository;
import com.example.clothingshop.repository.UserRepository;
import com.example.clothingshop.repository.VoucherRepository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import jakarta.persistence.PersistenceContext;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class OrderService {

    private static final Logger log = LoggerFactory.getLogger(OrderService.class);

    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final ShopOrderRepository shopOrderRepository;
    private final OrderItemRepository orderItemRepository;
    private final UserRepository userRepository;
    private final VoucherService voucherService;
    private final VoucherRepository voucherRepository;
    private final ApplicationEventPublisher eventPublisher;

    @PersistenceContext
    private EntityManager entityManager;


    @Autowired
    public OrderService(
            CartRepository cartRepository,
            CartItemRepository cartItemRepository,
            ShopOrderRepository shopOrderRepository,
            OrderItemRepository orderItemRepository,
            UserRepository userRepository,
            VoucherService voucherService,
            VoucherRepository voucherRepository,
            ApplicationEventPublisher eventPublisher) {

        this.cartRepository = cartRepository;
        this.cartItemRepository = cartItemRepository;
        this.shopOrderRepository = shopOrderRepository;
        this.orderItemRepository = orderItemRepository;
        this.userRepository = userRepository;
        this.voucherService = voucherService;
        this.voucherRepository = voucherRepository;
        this.eventPublisher = eventPublisher;
    }

        @Transactional
        public ShopOrder checkout(String email, CheckoutForm form) {

        if (email == null || email.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Không xác định được tài khoản người dùng.");
        }

        if (form == null) {
            throw new IllegalArgumentException(
                    "Thông tin đặt hàng không hợp lệ.");
        }

        validateCheckoutForm(form);

        User user = userRepository.findByEmailIgnoreCase(email.trim())
                .orElseThrow(() -> new IllegalArgumentException(
                        "Không tìm thấy tài khoản khách hàng."));

        if (!Boolean.TRUE.equals(user.getIsActive()) || user.getRole() == null
                || !"CUSTOMER".equals(user.getRole().getRoleName())) {
            throw new AccessDeniedException("Chỉ khách hàng đang hoạt động được đặt hàng.");
        }

        Cart cart = cartRepository.findByUser_UserId(user.getUserId())
                .orElseThrow(() -> new IllegalArgumentException(
                        "Bạn chưa có giỏ hàng."));

        List<CartItem> cartItems =
                cartItemRepository.findByCart_CartId(cart.getCartId());

        if (cartItems.isEmpty()) {
            throw new IllegalArgumentException(
                    "Giỏ hàng đang trống, không thể đặt hàng.");
        }

        ShopOrder order = new ShopOrder();

        order.setUser(user);
        order.setOrderCode(generateOrderCode());
        order.setOrderDate(LocalDateTime.now());

        order.setRecipientName(form.getRecipientName().trim());
        order.setRecipientPhone(form.getRecipientPhone().trim());
        order.setShippingAddress(form.getShippingAddress().trim());

        order.setOrderStatus("PENDING");
        order.setPaymentMethod(form.getPaymentMethod());
        order.setPaymentStatus("UNPAID");

        order.setNote(
                form.getNote() == null || form.getNote().trim().isEmpty()
                        ? null
                        : form.getNote().trim()
        );

        BigDecimal subtotal = BigDecimal.ZERO;

        order.setSubtotal(BigDecimal.ZERO);
        order.setShippingFee(BigDecimal.ZERO);
        order.setTotalAmount(BigDecimal.ZERO);

        order = shopOrderRepository.saveAndFlush(order);

        for (CartItem cartItem : cartItems) {

            Integer variantId =
                    cartItem.getProductVariant().getVariantId();

            Integer quantity = cartItem.getQuantity();

            if (quantity == null || quantity <= 0) {
                throw new IllegalArgumentException(
                        "Số lượng sản phẩm trong giỏ không hợp lệ.");
            }

            ProductVariant variant = entityManager.find(
                    ProductVariant.class,
                    variantId,
                    LockModeType.PESSIMISTIC_WRITE
            );

            if (variant == null) {
                throw new IllegalArgumentException(
                        "Không tìm thấy biến thể sản phẩm.");
            }

            entityManager.refresh(
                    variant,
                    LockModeType.PESSIMISTIC_WRITE
            );

            if (!Boolean.TRUE.equals(variant.getIsActive())
                    || !Boolean.TRUE.equals(
                    variant.getProduct().getIsActive())) {

                throw new IllegalArgumentException(
                        "Sản phẩm "
                                + variant.getProduct().getProductName()
                                + " hiện không còn kinh doanh.");
            }

            Integer stock = variant.getStockQuantity();

            if (stock == null || stock < quantity) {
                throw new IllegalArgumentException(
                        "Sản phẩm "
                                + variant.getProduct().getProductName()
                                + " không đủ số lượng tồn kho. "
                                + "Còn lại: "
                                + (stock == null ? 0 : stock));
            }

            BigDecimal unitPrice =
                    variant.getProduct().getBasePrice();

            if (unitPrice == null
                    || unitPrice.compareTo(BigDecimal.ZERO) < 0) {
                throw new IllegalArgumentException(
                        "Giá sản phẩm không hợp lệ.");
            }

            BigDecimal lineTotal = unitPrice.multiply(
                    BigDecimal.valueOf(quantity));

            subtotal = subtotal.add(lineTotal);

            OrderItem orderItem = new OrderItem();

            orderItem.setShopOrder(order);
            orderItem.setProductVariant(variant);
            orderItem.setQuantity(quantity);
            orderItem.setUnitPrice(unitPrice);
            orderItem.setLineTotal(lineTotal);

            orderItemRepository.save(orderItem);

            variant.setStockQuantity(stock - quantity);
            entityManager.persist(new StockTransaction(
                    variant, "SALE", -quantity, stock, stock - quantity,
                    order.getOrderCode(), "Xuất kho khi đặt hàng", user));
        }

        BigDecimal shippingFee = BigDecimal.ZERO;
        BigDecimal finalTotal = subtotal.add(shippingFee);
        String appliedVoucherCode = null;

        // Kiểm tra, trừ tiền và trừ 1 lượt sử dụng Voucher trong cùng transaction
        VoucherService.VoucherResult vResult =
                consumeVoucher(form.getVoucherCode(), subtotal, user.getEmail());
        if (vResult != null) {
            finalTotal = vResult.finalTotal().add(shippingFee);
            appliedVoucherCode = vResult.code();
        }

        order.setSubtotal(subtotal);
        order.setShippingFee(shippingFee);
        order.setTotalAmount(finalTotal);
        order.setVoucherCode(appliedVoucherCode);

        shopOrderRepository.save(order);

        cartItemRepository.deleteByCart_CartId(cart.getCartId());

        cart.setUpdatedAt(LocalDateTime.now());
        cartRepository.save(cart);

        log.info("Đặt hàng thành công, phát sự kiện gửi hóa đơn cho đơn {}.", order.getOrderId());
        eventPublisher.publishEvent(new OrderPlacedEvent(order.getOrderId()));
        return order;
    }

    @Transactional
    public ShopOrder checkoutNow(String email, Integer variantId, Integer quantity, CheckoutForm form) {
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("Không xác định được tài khoản người dùng.");
        }
        if (variantId == null || quantity == null || quantity <= 0 || quantity > 99) {
            throw new IllegalArgumentException("Sản phẩm hoặc số lượng mua không hợp lệ.");
        }
        if (form == null) {
            throw new IllegalArgumentException("Thông tin đặt hàng không hợp lệ.");
        }
        validateCheckoutForm(form);

        User user = userRepository.findByEmailIgnoreCase(email.trim())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tài khoản khách hàng."));
        if (!Boolean.TRUE.equals(user.getIsActive()) || user.getRole() == null
                || !"CUSTOMER".equals(user.getRole().getRoleName())) {
            throw new AccessDeniedException("Chỉ khách hàng đang hoạt động được đặt hàng.");
        }

        ProductVariant variant = entityManager.find(
                ProductVariant.class, variantId, LockModeType.PESSIMISTIC_WRITE);
        if (variant == null || !Boolean.TRUE.equals(variant.getIsActive())
                || !Boolean.TRUE.equals(variant.getProduct().getIsActive())) {
            throw new IllegalArgumentException("Sản phẩm không còn kinh doanh.");
        }
        entityManager.refresh(variant, LockModeType.PESSIMISTIC_WRITE);
        Integer stock = variant.getStockQuantity();
        if (stock == null || stock < quantity) {
            throw new IllegalArgumentException("Sản phẩm không đủ tồn kho. Còn lại: "
                    + (stock == null ? 0 : stock));
        }

        BigDecimal unitPrice = variant.getProduct().getBasePrice();
        if (unitPrice == null || unitPrice.compareTo(BigDecimal.ZERO) < 0) {
            throw new IllegalArgumentException("Giá sản phẩm không hợp lệ.");
        }

        BigDecimal lineTotal = unitPrice.multiply(BigDecimal.valueOf(quantity));
        BigDecimal finalTotal = lineTotal;
        String appliedVoucherCode = null;

        // Kiểm tra, trừ tiền và trừ 1 lượt sử dụng Voucher cho đơn Mua ngay
        VoucherService.VoucherResult vResult =
                consumeVoucher(form.getVoucherCode(), lineTotal, user.getEmail());
        if (vResult != null) {
            finalTotal = vResult.finalTotal();
            appliedVoucherCode = vResult.code();
        }

        ShopOrder order = new ShopOrder();
        order.setUser(user);
        order.setOrderCode(generateOrderCode());
        order.setOrderDate(LocalDateTime.now());
        order.setRecipientName(form.getRecipientName().trim());
        order.setRecipientPhone(form.getRecipientPhone().trim());
        order.setShippingAddress(form.getShippingAddress().trim());
        order.setOrderStatus("PENDING");
        order.setPaymentMethod(form.getPaymentMethod());
        order.setPaymentStatus("UNPAID");
        order.setNote(form.getNote() == null || form.getNote().isBlank() ? null : form.getNote().trim());

        order.setSubtotal(lineTotal);
        order.setShippingFee(BigDecimal.ZERO);
        order.setTotalAmount(finalTotal);
        order.setVoucherCode(appliedVoucherCode);
        order = shopOrderRepository.saveAndFlush(order);

        OrderItem item = new OrderItem();
        item.setShopOrder(order);
        item.setProductVariant(variant);
        item.setQuantity(quantity);
        item.setUnitPrice(unitPrice);
        item.setLineTotal(lineTotal);
        orderItemRepository.save(item);

        variant.setStockQuantity(stock - quantity);
        entityManager.persist(new StockTransaction(variant, "SALE", -quantity, stock, stock - quantity, order.getOrderCode(), "Xuất kho khi đặt hàng", user));
        log.info("Đặt hàng thành công, phát sự kiện gửi hóa đơn cho đơn {}.", order.getOrderId());
        eventPublisher.publishEvent(new OrderPlacedEvent(order.getOrderId()));
        return order;
    }

    private VoucherService.VoucherResult consumeVoucher(
            String rawCode, BigDecimal subtotal, String email) {
        if (rawCode == null || rawCode.trim().isEmpty()) {
            return null;
        }

        VoucherService.VoucherResult vResult =
                voucherService.evaluate(rawCode, subtotal, email);
        if (vResult == null || !vResult.valid()) {
            throw new IllegalArgumentException(
                    vResult != null ? vResult.message() : "Mã giảm giá không hợp lệ.");
        }

        Voucher voucher = voucherRepository.findByCodeIgnoreCase(vResult.code())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy mã giảm giá."));

        Voucher lockedVoucher = entityManager.find(
                Voucher.class,
                voucher.getVoucherId(),
                LockModeType.PESSIMISTIC_WRITE
        );
        entityManager.refresh(lockedVoucher, LockModeType.PESSIMISTIC_WRITE);

        if (lockedVoucher == null || Boolean.FALSE.equals(lockedVoucher.getIsActive())
                || lockedVoucher.getQuantity() == null || lockedVoucher.getQuantity() <= 0) {
            throw new IllegalArgumentException("Mã giảm giá đã hết lượt sử dụng.");
        }

        lockedVoucher.setQuantity(lockedVoucher.getQuantity() - 1);
        return vResult;
    }

    private void validateCheckoutForm(CheckoutForm form) {

        if (form.getRecipientName() == null
                || form.getRecipientName().trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Vui lòng nhập tên người nhận.");
        }

        if (form.getRecipientPhone() == null
                || !form.getRecipientPhone().trim()
                .matches("^[0-9+(). -]{9,20}$")) {
            throw new IllegalArgumentException(
                    "Số điện thoại không hợp lệ.");
        }

        if (form.getShippingAddress() == null
                || form.getShippingAddress().trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "Vui lòng nhập địa chỉ giao hàng.");
        }

        if (form.getPaymentMethod() == null
                || !List.of("COD", "BANK_TRANSFER")
                .contains(form.getPaymentMethod())) {
            throw new IllegalArgumentException(
                    "Phương thức thanh toán không hợp lệ.");
        }

        if (form.getRecipientName().trim().length() > 100
                || form.getRecipientPhone().trim().length() > 20
                || form.getShippingAddress().trim().length() > 300
                || (form.getNote() != null
                && form.getNote().length() > 500)) {
            throw new IllegalArgumentException(
                    "Thông tin đặt hàng vượt quá độ dài cho phép.");
        }
    }

    private String generateOrderCode() {
        return "DH" + UUID.randomUUID()
                .toString()
                .replace("-", "")
                .substring(0, 20)
                .toUpperCase();
    }
}