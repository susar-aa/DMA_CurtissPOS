<?php
/**
 * Curtiss POS - Storefront CMS Shell View
 * Stage 02: Sub-Route Shell (Full Implementation Scheduled for Stage 05)
 */
?>
<div style="max-width: 1380px; margin: 0 auto; display: flex; flex-direction: column; gap: 24px;">

    <!-- Shell Module Header -->
    <div class="online-shell-banner">
        <div>
            <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 6px;">
                <span style="display: inline-flex; align-items: center; justify-content: center; width: 30px; height: 30px; border-radius: 8px; background: #0f172a; color: #ffffff;">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path></svg>
                </span>
                <h1 style="font-size: 20px; font-weight: 800; color: #0f172a; margin: 0; letter-spacing: -0.02em;">Storefront Content Management & SEO</h1>
                <span style="display: inline-flex; align-items: center; gap: 5px; background: #f1f5f9; color: #475569; font-size: 11px; font-weight: 800; padding: 3px 10px; border-radius: 999px; text-transform: uppercase;">
                    Stage 05 Module
                </span>
            </div>
            <p style="font-size: 13px; color: #64748b; margin: 0; max-width: 780px; line-height: 1.5;">
                Central content management system for the public e-commerce storefront at <code>dma.trycurtiss.com</code>. Controls hero banners, promotional carousels, featured collections, and SEO metadata.
            </p>
        </div>

        <div style="display: flex; align-items: center; gap: 10px;">
            <a href="online_dashboard" class="online-action-btn btn-outline" style="text-decoration:none;">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M19 12H5M12 19l-7-7 7-7"/></svg>
                <span>Back to Overview</span>
            </a>
        </div>
    </div>

    <!-- Modular Shell Cards -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 16px;">
        <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; padding: 20px 22px;">
            <div style="font-size: 11px; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 8px;">Registered Online Customers</div>
            <div style="font-size: 26px; font-weight: 800; color: #0f172a;"><?= (int)($onlineCustCount ?? 0) ?></div>
            <div style="margin-top: 8px; font-size: 11.5px; color: #94a3b8;">Shared POS customer accounts verified via Phone OTP</div>
        </div>
        <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; padding: 20px 22px;">
            <div style="font-size: 11px; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 8px;">Saved Delivery Addresses</div>
            <div style="font-size: 26px; font-weight: 800; color: #0f172a;"><?= (int)($addressCount ?? 0) ?></div>
            <div style="margin-top: 8px; font-size: 11.5px; color: #94a3b8;">Customer-managed delivery destinations with default tags</div>
        </div>
        <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; padding: 20px 22px;">
            <div style="font-size: 11px; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 8px;">Customer Portal Access</div>
            <div style="font-size: 26px; font-weight: 800; color: #16a34a;">Active</div>
            <div style="margin-top: 8px; font-size: 11.5px; color: #94a3b8;">Storefront target: <code>dma.trycurtiss.com</code></div>
        </div>
    </div>

    <!-- Customer Identity & Storefront Portal Section -->
    <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 16px; padding: 26px 28px; box-shadow: 0 2px 8px rgba(15,23,42,0.04);">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; flex-wrap: wrap; gap: 10px;">
            <div style="display: flex; align-items: center; gap: 8px;">
                <span style="width: 8px; height: 8px; border-radius: 50%; background: #0f172a;"></span>
                <h2 style="font-size: 14px; font-weight: 800; color: #0f172a; margin: 0; text-transform: uppercase; letter-spacing: 0.05em;">Stage 05 Customer Identity & Storefront Portal</h2>
            </div>
            <div style="display: flex; gap: 10px;">
                <a href="../Website/login.php" target="_blank" class="online-action-btn btn-outline" style="text-decoration: none; font-size: 12px; height: 32px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                    <span>Storefront Sign In</span>
                </a>
                <a href="../Website/profile.php" target="_blank" class="online-action-btn btn-primary" style="text-decoration: none; font-size: 12px; height: 32px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                    <span>Customer Account Portal</span>
                </a>
            </div>
        </div>
        <ul style="font-size: 12.5px; color: #334155; line-height: 1.8; margin: 0; padding-left: 20px;">
            <li><strong>Phone + OTP Authentication</strong>: Single-use, 5-minute expiring 6-digit codes with rate limiting (max 3 per 15 min, 60s cooldown). Zero password requirements.</li>
            <li><strong>Shared Customer Record Linking</strong>: Normalizes mobile numbers and automatically links verified phones to existing POS customers—preventing duplicate customer masters.</li>
            <li><strong>Saved Delivery Addresses</strong>: Independent delivery address book per customer with default address designation and soft deletion.</li>
            <li><strong>Strict Financial Isolation</strong>: Online orders and POS in-store purchases are clearly partitioned with independent financial totals (Online Total Spent vs POS Total Spent).</li>
        </ul>
    </div>

</div>
