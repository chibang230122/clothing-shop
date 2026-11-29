package com.example.clothingshop.service;

import com.example.clothingshop.entity.ShopOrder;
import com.example.clothingshop.repository.OrderItemRepository;
import com.example.clothingshop.repository.ShopOrderRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;
import org.thymeleaf.context.Context;
import org.thymeleaf.spring6.SpringTemplateEngine;

import java.nio.charset.StandardCharsets;
import java.io.ByteArrayOutputStream;
import javax.xml.stream.XMLOutputFactory;
import javax.xml.stream.XMLStreamWriter;
import javax.xml.stream.XMLStreamException;
import java.util.Locale;

@Service
public class InvoiceService {
    private final ShopOrderRepository orders;
    private final OrderItemRepository items;
    private final SpringTemplateEngine templates;

    public InvoiceService(ShopOrderRepository orders, OrderItemRepository items, SpringTemplateEngine templates) {
        this.orders = orders;
        this.items = items;
        this.templates = templates;
    }

    public record Invoice(String email, String filename, byte[] content) {}

    @Transactional(readOnly = true)
    public Invoice export(long id) {
        ShopOrder order = orders.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        Context context = new Context(Locale.forLanguageTag("vi-VN"));
        context.setVariable("order", order);
        context.setVariable("items", items.findByShopOrder_OrderId(id));
        String html = templates.process("invoice/document", context);
        return new Invoice(order.getUser().getEmail(), "hoa-don-" + id + ".html", html.getBytes(StandardCharsets.UTF_8));
    }
    @Transactional(readOnly = true)
    public Invoice exportXml(long id) {
        ShopOrder order = orders.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        var output = new ByteArrayOutputStream();
        try {
            XMLStreamWriter xml = XMLOutputFactory.newFactory().createXMLStreamWriter(output, "UTF-8");
            try {
                xml.writeStartDocument("UTF-8", "1.0");
                xml.writeStartElement("Invoice");
                xml.writeAttribute("currency", "VND");
                element(xml, "Seller", "Clothing Shop");
                element(xml, "OrderId", order.getOrderId());
                element(xml, "OrderCode", order.getOrderCode());
                element(xml, "OrderDate", order.getOrderDate());
                element(xml, "RecipientName", order.getRecipientName());
                element(xml, "ShippingAddress", order.getShippingAddress());
                element(xml, "OrderStatus", order.getOrderStatus());
                element(xml, "PaymentMethod", order.getPaymentMethod());
                element(xml, "PaymentStatus", order.getPaymentStatus());
                xml.writeStartElement("Items");
                for (var item : items.findByShopOrder_OrderId(id)) {
                    xml.writeStartElement("Item");
                    var variant = item.getProductVariant();
                    element(xml, "ProductName", variant.getProduct().getProductName());
                    element(xml, "Size", variant.getSize());
                    element(xml, "Color", variant.getColor());
                    element(xml, "Quantity", item.getQuantity());
                    element(xml, "UnitPrice", item.getUnitPrice());
                    element(xml, "LineTotal", item.getLineTotal());
                    xml.writeEndElement();
                }
                xml.writeEndElement();
                element(xml, "Subtotal", order.getSubtotal());
                element(xml, "ShippingFee", order.getShippingFee());
                element(xml, "TotalAmount", order.getTotalAmount());
                xml.writeEndElement();
                xml.writeEndDocument();
                xml.flush();
            } finally {
                xml.close();
            }
            return new Invoice(order.getUser().getEmail(), "hoa-don-" + id + ".xml", output.toByteArray());
        } catch (XMLStreamException ex) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Không thể tạo hóa đơn XML.", ex);
        }
    }

    private static void element(XMLStreamWriter xml, String name, Object value) throws XMLStreamException {
        xml.writeStartElement(name);
        if (value != null) {
            xml.writeCharacters(value instanceof java.math.BigDecimal amount ? amount.toPlainString() : value.toString());
        }
        xml.writeEndElement();
    }
}
