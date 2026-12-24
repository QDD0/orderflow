package org.example.orderflow.security;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.io.IOException;

@Component
public class GoogleLoginSuccessHandler implements AuthenticationSuccessHandler {
    private final JwtTokenProvider jwtTokenProvider;
    private final String frontendUrl;

    public GoogleLoginSuccessHandler(
            JwtTokenProvider jwtTokenProvider,
            @Value("${app.frontend-url}") String frontendUrl
    ) {
        this.jwtTokenProvider = jwtTokenProvider;
        this.frontendUrl = frontendUrl.replaceAll("/+$", "");
    }

    @Override
    public void onAuthenticationSuccess(
            HttpServletRequest request,
            HttpServletResponse response,
            Authentication authentication
    ) throws IOException, ServletException {
        if (!(authentication.getPrincipal() instanceof OAuth2User user)) {
            SecurityContextHolder.clearContext();
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Google did not return an OAuth2 user");
            return;
        }

        String email = user.getAttribute("email");
        if (!StringUtils.hasText(email)) {
            SecurityContextHolder.clearContext();
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Google did not return an email address");
            return;
        }

        String token = jwtTokenProvider.generateToken(email);
        response.sendRedirect(frontendUrl + "/auth/oauth2/callback#token=" + token);
    }
}
