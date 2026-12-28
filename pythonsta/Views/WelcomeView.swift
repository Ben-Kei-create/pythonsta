//
//  WelcomeView.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//

import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var appState: AppState

    @State private var appeared   = false
    @State private var mascotFloat = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // ── Background ──────────────────────────────────────────
                LinearGradient(
                    colors: [Color(hex: "#5C44F5"), Color(hex: "#4026D9")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Subtle inner glow at top
                RadialGradient(
                    colors: [Color.white.opacity(0.08), Color.clear],
                    center: .top,
                    startRadius: 0,
                    endRadius: geo.size.height * 0.55
                )
                .ignoresSafeArea()

                // ── Main layout ──────────────────────────────────────────
                VStack(spacing: 0) {

                    // Logo area
                    LogoArea()
                        .padding(.top, 20)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : -10)
                        .animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)

                    Spacer()

                    // Hero — ~35 % of screen height, floating
                    MascotPlaceholder(size: min(geo.size.height * 0.28, 220))
                        .offset(y: mascotFloat ? -8 : 8)
                        .animation(
                            .easeInOut(duration: 2.2).repeatForever(autoreverses: true),
                            value: mascotFloat
                        )
                        .opacity(appeared ? 1 : 0)
                        .scaleEffect(appeared ? 1 : 0.88)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2), value: appeared)

                    Spacer()

                    // Headline
                    Text("Pythonを\nもっと楽しく。")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 12)
                        .animation(.easeOut(duration: 0.5).delay(0.35), value: appeared)

                    // Description
                    Text("ゲーム感覚で学べる\n新しいPython学習アプリ")
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.top, 12)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 10)
                        .animation(.easeOut(duration: 0.5).delay(0.45), value: appeared)

                    Spacer()

                    // Primary CTA
                    Button {
                        appState.navigateAfterWelcome()
                    } label: {
                        Text("はじめる")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#1D2433"))
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color(hex: "#B9F238"))
                            .clipShape(Capsule())
                            .shadow(color: Color(hex: "#B9F238").opacity(0.45), radius: 16, x: 0, y: 8)
                    }
                    .frame(width: min(geo.size.width * 0.80, 420))
                    .opacity(appeared ? 1 : 0)
                    .scaleEffect(appeared ? 1 : 0.94)
                    .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.55), value: appeared)

                    Text(AppLinks.trademarkNotice)
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.70))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.top, 18)
                        .opacity(appeared ? 1 : 0)

                    Spacer().frame(height: 36)
                }
            }
        }
        .onAppear {
            appeared     = true
            mascotFloat  = true
        }
    }
}

// MARK: - Logo area

private struct LogoArea: View {
    var body: some View {
        VStack(spacing: 6) {
            // Small mascot badge near logo
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "lizard.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.pythonLime)
            }

            Text("PythonSta")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
    }
}

#Preview {
    WelcomeView()
        .environmentObject(AppState())
}
