package org.example.orderflow.config;

import org.example.orderflow.dto.JwtAuthenticationFilter;
import org.example.orderflow.security.GoogleLoginSuccessHandler;
import org.example.orderflow.security.GoogleOAuth2UserService;
import org.example.orderflow.security.JwtTokenProvider;
import org.example.orderflow.services.ClientDetailService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.authentication.HttpStatusEntryPoint;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {
    private final ClientDetailService clientDetailService;
    private final JwtTokenProvider jwtTokenProvider;
    private final GoogleOAuth2UserService googleOAuth2UserService;
    private final GoogleLoginSuccessHandler googleLoginSuccessHandler;
    private final String frontendUrl;

    public SecurityConfig(
            ClientDetailService clientDetailService,
            JwtTokenProvider jwtTokenProvider,
            GoogleOAuth2UserService googleOAuth2UserService,
            GoogleLoginSuccessHandler googleLoginSuccessHandler,
            @Value("${app.frontend-url}") String frontendUrl
    ) {
        this.clientDetailService = clientDetailService;
        this.jwtTokenProvider = jwtTokenProvider;
        this.googleOAuth2UserService = googleOAuth2UserService;
        this.googleLoginSuccessHandler = googleLoginSuccessHandler;
        this.frontendUrl = frontendUrl.replaceAll("/+$", "");
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/create/**", "/personal/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.DELETE, "/review/**").hasRole("ADMIN")
                        .requestMatchers("/").permitAll()
                        .requestMatchers("/auth/login", "/auth/register").permitAll()
                        .requestMatchers(HttpMethod.POST, "/payments/webhook").permitAll()
                        .requestMatchers(HttpMethod.GET, "/review/has-reviewed").hasAnyRole("USER", "ADMIN")
                        .requestMatchers(HttpMethod.GET, "/history").hasAnyRole("USER", "ADMIN")
                        .requestMatchers(HttpMethod.GET,
                                "/soon",
                                "/catalog",
                                "/catalog/**",
                                "/category",
                                "/category/**",
                                "/brand",
                                "/brand/**",
                                "/files/view",
                                "/review",
                                "/review/**"
                        ).permitAll()
                        .anyRequest().hasAnyRole("USER", "ADMIN")
                )
                .oauth2Login(oauth2 -> oauth2
                        .userInfoEndpoint(userInfo ->
                                userInfo.oidcUserService(googleOAuth2UserService))
                        .successHandler(googleLoginSuccessHandler)
                        .failureHandler((request, response, exception) ->
                                response.sendRedirect(frontendUrl + "/auth/login?googleError=1"))
                )
                .formLogin(form -> form.disable())
                .httpBasic(basic -> basic.disable())
                .logout(logout -> logout.disable())
                .exceptionHandling(exceptions -> exceptions
                        .authenticationEntryPoint(new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED)))
                .addFilterBefore(
                        new JwtAuthenticationFilter(jwtTokenProvider, clientDetailService),
                        UsernamePasswordAuthenticationFilter.class
                );
        return http.build();
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration configuration) throws Exception {
        return configuration.getAuthenticationManager();
    }
}
