package com.example.demo.service;

import com.example.demo.dto.AuthResponse;
import com.example.demo.model.RefreshToken;
import com.example.demo.model.Rol;
import com.example.demo.model.Usuario;
import com.example.demo.repository.RefreshTokenRepository;
import com.example.demo.repository.UsuarioRepository;
import com.example.demo.security.TokenService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final TokenService tokenService;
    private final long refreshDays;

    public AuthService(UsuarioRepository usuarioRepository,
                       RefreshTokenRepository refreshTokenRepository,
                       PasswordEncoder passwordEncoder,
                       TokenService tokenService,
                       @Value("${app.jwt.refresh-days}") long refreshDays) {
        this.usuarioRepository = usuarioRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.passwordEncoder = passwordEncoder;
        this.tokenService = tokenService;
        this.refreshDays = refreshDays;
    }

    @Transactional
    public AuthResponse login(String username, String password) {
        Usuario usuario = usuarioRepository.findByUsername(username)
                .filter(u -> passwordEncoder.matches(password, u.getPassword()))
                // Mismo mensaje si falla el usuario o la contraseña: no revela cuál existe
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Usuario o contraseña incorrectos"));
        return emitirTokens(usuario);
    }

    @Transactional
    public AuthResponse registrar(String username, String password) {
        if (usuarioRepository.existsByUsername(username)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "El nombre de usuario ya existe");
        }
        Usuario usuario = usuarioRepository.save(
                new Usuario(username, passwordEncoder.encode(password), Rol.CLIENTE));
        return emitirTokens(usuario);
    }

    // Renovación con rotación: el refresh token usado se elimina y se entrega uno nuevo.
    // noRollbackFor: si el token expiró, igual se confirma su eliminación antes de responder 401.
    @Transactional(noRollbackFor = ResponseStatusException.class)
    public AuthResponse renovar(String refreshToken) {
        RefreshToken actual = refreshTokenRepository.findByToken(refreshToken)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Refresh token inválido"));
        refreshTokenRepository.delete(actual);
        if (actual.getExpiraEn().isBefore(Instant.now())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Refresh token expirado");
        }
        return emitirTokens(actual.getUsuario());
    }

    @Transactional
    public void logout(String refreshToken) {
        refreshTokenRepository.findByToken(refreshToken).ifPresent(refreshTokenRepository::delete);
    }

    private AuthResponse emitirTokens(Usuario usuario) {
        String accessToken = tokenService.generarAccessToken(usuario);
        RefreshToken refresh = refreshTokenRepository.save(new RefreshToken(
                UUID.randomUUID().toString(), usuario, Instant.now().plus(refreshDays, ChronoUnit.DAYS)));
        return new AuthResponse(accessToken, refresh.getToken(), usuario.getUsername(), usuario.getRol().name());
    }
}
