<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Micro Investment Planner - Grow Your Wealth</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="assets/css/style.css" rel="stylesheet">
</head>
<body>
    <!-- 🌟 Navigation -->
    <nav class="navbar navbar-expand-lg navbar-glass fixed-top">
        <div class="container">
            <a class="navbar-brand" href="#">
                <i class="fas fa-coins me-2"></i>Micro Investment Planner
            </a>
            <div class="navbar-nav ms-auto">
                <a href="login.jsp" class="btn btn-gold me-2">Login</a>
                <a href="register.jsp" class="btn btn-outline-light">Get Started</a>
            </div>
        </div>
    </nav>

    <!-- 🚀 Hero Section -->
    <section class="hero-section d-flex align-items-center">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6 fade-in-up">
                    <h1 class="display-3 fw-bold mb-4">
                        Grow Your <span class="text-warning">Wealth</span> with Smart Micro Investments
                    </h1>
                    <p class="lead mb-4">
                        Start your investment journey with small steps. Track, manage, and grow your wealth efficiently with our powerful investment planning tools.
                    </p>
                    <div class="d-flex gap-3 flex-wrap">
                        <a href="register.jsp" class="btn btn-gold btn-lg">
                            <i class="fas fa-rocket me-2"></i>Start Investing
                        </a>
                        <a href="#features" class="btn btn-outline-light btn-lg">
                            <i class="fas fa-chart-line me-2"></i>Learn More
                        </a>
                    </div>
                    <div class="mt-4 d-flex gap-4">
                        <div class="text-center">
                            <h3 class="text-warning fw-bold">₹10Cr+</h3>
                            <small>Portfolios Managed</small>
                        </div>
                        <div class="text-center">
                            <h3 class="text-warning fw-bold">50K+</h3>
                            <small>Happy Investors</small>
                        </div>
                        <div class="text-center">
                            <h3 class="text-warning fw-bold">12%+</h3>
                            <small>Avg. Returns</small>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6 slide-in-right">
                    <div class="glass-card p-4 text-center">
                        <div class="position-relative">
                            <canvas id="heroChart" height="300"></canvas>
                            <div class="position-absolute top-50 start-50 translate-middle">
                                <h4 class="text-warning mb-0">+45.8%</h4>
                                <small>Portfolio Growth</small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 💫 Features Section -->
    <section id="features" class="py-5">
        <div class="container">
            <div class="text-center mb-5">
                <h2 class="display-5 fw-bold mb-3">Why Choose Our Platform?</h2>
                <p class="lead">Powerful features designed for modern investors</p>
            </div>
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="glass-card p-4 text-center h-100">
                        <div class="feature-icon mb-3">
                            <i class="fas fa-shield-alt fa-3x text-warning"></i>
                        </div>
                        <h4>Secure & Safe</h4>
                        <p>Bank-level security with encrypted data protection and secure transactions.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="glass-card p-4 text-center h-100">
                        <div class="feature-icon mb-3">
                            <i class="fas fa-chart-pie fa-3x text-warning"></i>
                        </div>
                        <h4>Smart Analytics</h4>
                        <p>Advanced portfolio analysis and growth projections with real-time insights.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="glass-card p-4 text-center h-100">
                        <div class="feature-icon mb-3">
                            <i class="fas fa-mobile-alt fa-3x text-warning"></i>
                        </div>
                        <h4>Mobile Friendly</h4>
                        <p>Access your portfolio anytime, anywhere with our responsive design.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 📊 Calculators Section -->
    <section class="py-5 bg-dark">
        <div class="container">
            <div class="text-center mb-5">
                <h2 class="display-5 fw-bold mb-3">Investment Calculators</h2>
                <p class="lead">Plan your financial future with our powerful calculators</p>
            </div>
            <div class="row g-4">
                <div class="col-md-6">
                    <div class="glass-card p-4">
                        <h4 class="text-warning mb-4"><i class="fas fa-calculator me-2"></i>SIP Calculator</h4>
                        <div class="mb-3">
                            <label class="form-label">Monthly Investment (₹)</label>
                            <input type="number" class="form-glass" id="sipAmount" value="5000" min="500">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Expected Annual Return (%)</label>
                            <input type="number" class="form-glass" id="sipReturn" value="12" step="0.1">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Investment Period (Years)</label>
                            <input type="number" class="form-glass" id="sipYears" value="10" min="1">
                        </div>
                        <div id="sipResult" class="mt-4"></div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="glass-card p-4">
                        <h4 class="text-warning mb-4"><i class="fas fa-chart-bar me-2"></i>Lumpsum Calculator</h4>
                        <div class="mb-3">
                            <label class="form-label">Investment Amount (₹)</label>
                            <input type="number" class="form-glass" id="lumpsumAmount" value="100000" min="1000">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Expected Annual Return (%)</label>
                            <input type="number" class="form-glass" id="lumpsumReturn" value="12" step="0.1">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Investment Period (Years)</label>
                            <input type="number" class="form-glass" id="lumpsumYears" value="5" min="1">
                        </div>
                        <div id="lumpsumResult" class="mt-4"></div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- 🎯 CTA Section -->
    <section class="py-5">
        <div class="container text-center">
            <div class="glass-card p-5">
                <h2 class="display-6 fw-bold mb-3">Ready to Start Your Investment Journey?</h2>
                <p class="lead mb-4">Join thousands of investors who are already growing their wealth with us</p>
                <a href="register.jsp" class="btn btn-gold btn-lg">
                    <i class="fas fa-user-plus me-2"></i>Create Free Account
                </a>
            </div>
        </div>
    </section>

    <!-- 🦶 Footer -->
    <footer class="bg-dark py-4 mt-5">
        <div class="container text-center">
            <p class="mb-0">&copy; 2024 Micro Investment Planner. All rights reserved.</p>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="assets/js/script.js"></script>
    <script>
        // Hero chart animation
        const heroCtx = document.getElementById('heroChart').getContext('2d');
        new Chart(heroCtx, {
            type: 'line',
            data: {
                labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
                datasets: [{
                    data: [100, 150, 200, 280, 350, 458],
                    borderColor: '#FFD700',
                    backgroundColor: 'rgba(255, 215, 0, 0.1)',
                    borderWidth: 4,
                    tension: 0.4,
                    fill: true
                }]
            },
            options: {
                responsive: true,
                plugins: { legend: { display: false } },
                scales: {
                    y: { display: false },
                    x: { display: false }
                },
                elements: {
                    point: { radius: 0 }
                }
            }
        });
    </script>
</body>
</html>