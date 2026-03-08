package com.example.devsecops.model;

import java.math.BigDecimal;

public record Product(String id, String name, BigDecimal price, boolean active) {
}
