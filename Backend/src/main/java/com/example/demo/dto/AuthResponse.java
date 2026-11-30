package com.example.demo.dto;

// Respuesta de login, registro y renovación
public record AuthResponse(String accessToken, String refreshToken, String username, String rol) {
}
