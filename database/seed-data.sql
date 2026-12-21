-- BreakTest Seed Data
-- Contains required system data and test users with known credentials

-- ======================
-- System Data (Required)
-- ======================

-- Permission Groups
INSERT INTO `groups` (name, description) VALUES
  ('Administrator', 'Can perform all actions'),
  ('Group Leader', 'Can manage self and other group members'),
  ('Billing Manager', 'Can manage billing'),
  ('Standard', 'Can interact with social network'),
  ('Restricted', 'Limited interaction with social network');

-- Permissions
INSERT INTO permissions (name, description) VALUES
  ('create_user', 'Ability to create new users'),
  ('read_user', 'Ability to read user information'),
  ('update_user', 'Ability to update users'),
  ('delete_user', 'Ability to delete user'),
  ('create_group', 'Ability to create new groups'),
  ('read_group', 'Ability to view group information'),
  ('update_group', 'Ability to modify group details'),
  ('delete_group', 'Ability to remove groups'),
  ('create_billing', 'Ability to create billing methods'),
  ('read_billing', 'Ability to view billing information'),
  ('update_billing', 'Ability to update billing details'),
  ('delete_billing', 'Ability to remove billing methods'),
  ('create_post', 'Ability to create new posts'),
  ('read_post', 'Ability to read posts'),
  ('update_post', 'Ability to edit posts'),
  ('delete_post', 'Ability to delete posts'),
  ('create_approved_post', 'Ability to create approved posts'),
  ('read_approved_post', 'Ability to view approved posts'),
  ('update_approved_post', 'Ability to edit approved posts'),
  ('delete_approved_post', 'Ability to delete approved posts');

-- Group-Permission Assignments
-- Administrator: Full access to user management
INSERT INTO group_permissions (group_id, permission_id)
SELECT g.id, p.id FROM `groups` g, permissions p
WHERE g.name = 'Administrator' AND p.name IN ('create_user', 'read_user', 'update_user', 'delete_user');

-- Group Leader: Manage groups
INSERT INTO group_permissions (group_id, permission_id)
SELECT g.id, p.id FROM `groups` g, permissions p
WHERE g.name = 'Group Leader' AND p.name IN ('create_group', 'read_group', 'update_group', 'delete_group');

-- Billing Manager: Manage billing
INSERT INTO group_permissions (group_id, permission_id)
SELECT g.id, p.id FROM `groups` g, permissions p
WHERE g.name = 'Billing Manager' AND p.name IN ('create_billing', 'read_billing', 'update_billing', 'delete_billing');

-- Standard: Social network access
INSERT INTO group_permissions (group_id, permission_id)
SELECT g.id, p.id FROM `groups` g, permissions p
WHERE g.name = 'Standard' AND p.name IN ('create_post', 'read_post', 'update_post', 'delete_post');

-- Restricted: Limited access
INSERT INTO group_permissions (group_id, permission_id)
SELECT g.id, p.id FROM `groups` g, permissions p
WHERE g.name = 'Restricted' AND p.name IN ('create_approved_post', 'read_approved_post', 'update_approved_post', 'delete_approved_post');

-- Default Chat Room
INSERT INTO chat_rooms (name, description) VALUES
  ('General', 'The main chat room for all users');

-- Greywire community starter rooms (Breakroom migration 092). Room names are
-- unique per site, so Greywire has its own General; lookups by name below
-- say which site they mean.
INSERT INTO chat_rooms (name, description, is_active, is_default, discoverable, site) VALUES
  ('General', 'Say hello to other Greywire players.', true, true, true, 'greywire'),
  ('Gear and Tone', 'Pedals, amps, settings and the sounds you are chasing.', true, true, true, 'greywire'),
  ('Gigs and Bands', 'Shows, practice, and finding people to play with.', true, true, true, 'greywire');

-- System Email Templates
INSERT INTO system_emails (email_key, from_address, subject, html_content) VALUES
  ('signup_verification', 'noreply@prosaurus.com', 'Verify your Breakroom account',
   '<h1>Welcome to Breakroom!</h1><p>Please verify your email by clicking the link below:</p><p><a href="https://local.prosaurus.com/verify?token={{verification_token}}">Verify Email</a></p>'),
  ('password_reset', 'noreply@prosaurus.com', 'Reset Your Breakroom Password',
   '<p>Click the link to reset your password: <a href="https://local.prosaurus.com/reset-password?token={{reset_token}}">Reset Password</a></p>');

-- Greywire versions (Breakroom migration 091, with 093's greywirestudio.com
-- sender). The backend picks a template by the request's site and falls back
-- to the Prosaurus one, so without these a Greywire request got Breakroom mail.
INSERT INTO system_emails (email_key, site, from_address, subject, description, html_content) VALUES
('signup_verification', 'greywire', 'Greywire Studio <noreply@greywirestudio.com>',
 'Verify your email for the Greywire community',
 'Sent on signup from community.greywirestudio.com. Placeholder: {{verification_token}}',
'<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body style="margin: 0; padding: 0; background-color: #e8e6e1; font-family: Arial, Helvetica, sans-serif;">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background-color: #e8e6e1; padding: 40px 20px;">
    <tr>
      <td align="center">
        <table role="presentation" width="600" cellspacing="0" cellpadding="0" style="background-color: #ffffff; border-radius: 8px; overflow: hidden;">
          <tr>
            <td style="background-color: #141619; padding: 32px 40px; border-bottom: 4px solid #d07a3e;">
              <p style="color: #d07a3e; margin: 0; font-size: 13px; letter-spacing: 2px; text-transform: uppercase;">Greywire Studio</p>
              <h1 style="color: #e8e6e1; margin: 8px 0 0; font-size: 26px; font-weight: 600;">Welcome to the community</h1>
            </td>
          </tr>
          <tr>
            <td style="padding: 36px 40px;">
              <p style="color: #33383e; font-size: 16px; line-height: 1.6; margin: 0 0 20px;">
                Thanks for signing up. The Greywire community is where Greywire pedal owners chat,
                share recordings and practice with their bands.
              </p>
              <p style="color: #33383e; font-size: 16px; line-height: 1.6; margin: 0 0 24px;">
                Please verify your email address to finish setting up your account:
              </p>
              <table role="presentation" width="100%" cellspacing="0" cellpadding="0">
                <tr>
                  <td align="center" style="padding: 4px 0 28px;">
                    <a href="https://community.greywirestudio.com/verify?token={{verification_token}}"
                       style="display: inline-block; background-color: #d07a3e; color: #141619; text-decoration: none; padding: 14px 36px; border-radius: 6px; font-size: 16px; font-weight: 700;">
                      Verify My Email
                    </a>
                  </td>
                </tr>
              </table>
              <p style="color: #33383e; font-size: 15px; line-height: 1.6; margin: 0 0 20px;">
                Then claim your pedal: enter the serial number your pedal reports, and you are in.
                Membership is free with every Greywire pedal.
              </p>
              <p style="color: #6b7077; font-size: 13px; line-height: 1.5; margin: 0;">
                If the button does not work, copy and paste this link into your browser:<br>
                <a href="https://community.greywirestudio.com/verify?token={{verification_token}}" style="color: #b0612a; word-break: break-all;">https://community.greywirestudio.com/verify?token={{verification_token}}</a>
              </p>
            </td>
          </tr>
          <tr>
            <td style="background-color: #f4f3f0; padding: 20px 40px; text-align: center; border-top: 1px solid #e0ded8;">
              <p style="color: #6b7077; font-size: 13px; margin: 0;">This link expires in 1 hour for your security.</p>
              <p style="color: #9ba0a6; font-size: 12px; margin: 12px 0 0;">Greywire Studio &mdash; <a href="https://greywirestudio.com" style="color: #9ba0a6;">greywirestudio.com</a></p>
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>'),

('password_reset', 'greywire', 'Greywire Studio <noreply@greywirestudio.com>',
 'Reset your Greywire community password',
 'Sent from the forgot-password page on community.greywirestudio.com. Placeholder: {{reset_token}}',
'<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body style="margin: 0; padding: 0; background-color: #e8e6e1; font-family: Arial, Helvetica, sans-serif;">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background-color: #e8e6e1; padding: 40px 20px;">
    <tr>
      <td align="center">
        <table role="presentation" width="600" cellspacing="0" cellpadding="0" style="background-color: #ffffff; border-radius: 8px; overflow: hidden;">
          <tr>
            <td style="background-color: #141619; padding: 32px 40px; border-bottom: 4px solid #d07a3e;">
              <p style="color: #d07a3e; margin: 0; font-size: 13px; letter-spacing: 2px; text-transform: uppercase;">Greywire Studio</p>
              <h1 style="color: #e8e6e1; margin: 8px 0 0; font-size: 26px; font-weight: 600;">Reset your password</h1>
            </td>
          </tr>
          <tr>
            <td style="padding: 36px 40px;">
              <p style="color: #33383e; font-size: 16px; line-height: 1.6; margin: 0 0 24px;">
                We received a request to reset the password for your Greywire community account.
                Click the button below to choose a new one. This link expires in 1 hour.
              </p>
              <table role="presentation" width="100%" cellspacing="0" cellpadding="0">
                <tr>
                  <td align="center" style="padding: 4px 0 28px;">
                    <a href="https://community.greywirestudio.com/reset-password?token={{reset_token}}"
                       style="display: inline-block; background-color: #d07a3e; color: #141619; text-decoration: none; padding: 14px 36px; border-radius: 6px; font-size: 16px; font-weight: 700;">
                      Reset Password
                    </a>
                  </td>
                </tr>
              </table>
              <p style="color: #33383e; font-size: 15px; line-height: 1.6; margin: 0;">
                If you did not ask to reset your password, you can ignore this email.
              </p>
            </td>
          </tr>
          <tr>
            <td style="background-color: #f4f3f0; padding: 20px 40px; text-align: center; border-top: 1px solid #e0ded8;">
              <p style="color: #9ba0a6; font-size: 12px; margin: 0;">Greywire Studio &mdash; <a href="https://greywirestudio.com" style="color: #9ba0a6;">greywirestudio.com</a></p>
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>'),

('alternate_email_verification', 'greywire', 'Greywire Studio <noreply@greywirestudio.com>',
 'Confirm your alternate email for the Greywire community',
 'Sent when a user adds an alternate email on community.greywirestudio.com. Placeholder: {{alternate_verification_token}}',
'<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body style="margin: 0; padding: 0; background-color: #e8e6e1; font-family: Arial, Helvetica, sans-serif;">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background-color: #e8e6e1; padding: 40px 20px;">
    <tr>
      <td align="center">
        <table role="presentation" width="600" cellspacing="0" cellpadding="0" style="background-color: #ffffff; border-radius: 8px; overflow: hidden;">
          <tr>
            <td style="background-color: #141619; padding: 32px 40px; border-bottom: 4px solid #d07a3e;">
              <p style="color: #d07a3e; margin: 0; font-size: 13px; letter-spacing: 2px; text-transform: uppercase;">Greywire Studio</p>
              <h1 style="color: #e8e6e1; margin: 8px 0 0; font-size: 26px; font-weight: 600;">Confirm your alternate email</h1>
            </td>
          </tr>
          <tr>
            <td style="padding: 36px 40px;">
              <p style="color: #33383e; font-size: 16px; line-height: 1.6; margin: 0 0 24px;">
                Someone added this address as an alternate email on a Greywire community account.
                Confirm it below to receive account notices here as well.
              </p>
              <table role="presentation" width="100%" cellspacing="0" cellpadding="0">
                <tr>
                  <td align="center" style="padding: 4px 0 28px;">
                    <a href="https://community.greywirestudio.com/verify-alternate-email?token={{alternate_verification_token}}"
                       style="display: inline-block; background-color: #d07a3e; color: #141619; text-decoration: none; padding: 14px 36px; border-radius: 6px; font-size: 16px; font-weight: 700;">
                      Confirm Alternate Email
                    </a>
                  </td>
                </tr>
              </table>
              <p style="color: #6b7077; font-size: 13px; line-height: 1.5; margin: 0;">
                If you did not expect this email, you can ignore it. This address will not receive
                anything unless the link above is clicked.
              </p>
            </td>
          </tr>
          <tr>
            <td style="background-color: #f4f3f0; padding: 20px 40px; text-align: center; border-top: 1px solid #e0ded8;">
              <p style="color: #6b7077; font-size: 13px; margin: 0;">This link expires in 1 hour for your security.</p>
              <p style="color: #9ba0a6; font-size: 12px; margin: 12px 0 0;">Greywire Studio &mdash; <a href="https://greywirestudio.com" style="color: #9ba0a6;">greywirestudio.com</a></p>
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>');

-- Instruments for the Sessions dropdowns and musician profiles (Breakroom
-- migrations 004 and 094)
INSERT IGNORE INTO instruments (name) VALUES
  ('Guitar'),
  ('Bass'),
  ('Drums'),
  ('Keyboards'),
  ('Vocals'),
  ('Saxophone'),
  ('Trumpet'),
  ('Violin'),
  ('Other'),
  ('Acoustic Guitar'),
  ('Banjo'),
  ('Cello'),
  ('Clarinet'),
  ('DJ / Turntables'),
  ('Double Bass'),
  ('Flute'),
  ('Harmonica'),
  ('Lap Steel'),
  ('Mandolin'),
  ('Organ'),
  ('Pedal Steel'),
  ('Percussion'),
  ('Piano'),
  ('Synthesizer'),
  ('Trombone'),
  ('Ukulele'),
  ('Viola');

-- Greywire pedal catalog shown on the apps' Home (Breakroom migration 101)
INSERT INTO greywire_catalog (slug, name, type, blurb, status, tier, sort_order) VALUES
  ('flashover', 'Flashover', 'Analog distortion / overdrive',
   'A classic op-amp distortion with a tone control, soft or hard clipping, and knobs Switchyard can set for you.',
   'Prototyping', 'main', 1),
  ('switchyard', 'Switchyard', 'Control pedal',
   'Two footswitches, a song and part readout, and a direct connection to your phone. The brain of the board.',
   'Design', 'main', 2),
  ('tap-changer', 'Tap Changer', 'Clean boost',
   'More volume with no change in tone, for solos or for pushing an amp harder.',
   'Planned', 'upcoming', 3),
  ('three-phase', 'Three Phase', 'Phaser',
   'The classic swirl, from a slow sweep to a fast, watery wobble.',
   'Planned', 'upcoming', 4),
  ('rolling-blackout', 'Rolling Blackout', 'Tremolo',
   'Rhythmic volume pulsing, from a gentle throb to a hard chop, like vintage amps.',
   'Planned', 'upcoming', 5),
  ('double-circuit', 'Double Circuit', 'Chorus',
   'Shimmering chorus and wobbling vibrato that make one guitar sound like two.',
   'Planned', 'upcoming', 6);

-- ======================
-- Test Users
-- ======================
-- All test users use the password: TestPassword123!
-- Hash is SHA-256(password + salt) as hex string

-- Test Admin User
-- Password: TestPassword123!
-- Salt: testsalt_admin_00000000000
-- Hash: SHA-256("TestPassword123!" + "testsalt_admin_00000000000")
INSERT INTO users (handle, first_name, last_name, email, email_verified, hash, salt) VALUES
  ('testadmin', 'Test', 'Admin', 'testadmin@test.local', TRUE,
   'PLACEHOLDER_HASH_ADMIN', 'testsalt_admin_00000000000');

-- Test Standard User
-- Password: TestPassword123!
INSERT INTO users (handle, first_name, last_name, email, email_verified, hash, salt) VALUES
  ('testuser', 'Test', 'User', 'testuser@test.local', TRUE,
   'PLACEHOLDER_HASH_USER', 'testsalt_user_000000000000');

-- Test Unverified User (for testing verification flow)
-- Password: TestPassword123!
INSERT INTO users (handle, first_name, last_name, email, email_verified, verification_token, verification_expires_at, hash, salt) VALUES
  ('testunverified', 'Test', 'Unverified', 'testunverified@test.local', FALSE,
   'test-verification-token-12345', DATE_ADD(NOW(), INTERVAL 1 HOUR),
   'PLACEHOLDER_HASH_UNVERIFIED', 'testsalt_unverified_000000');

-- Greywire member (owns a claimed pedal from the start, so the member side of
-- the Greywire apps and site can be tested without claiming first)
-- Password: TestPass123
INSERT INTO users (handle, first_name, last_name, email, email_verified, signup_site, greywire_joined_at, hash, salt) VALUES
  ('testmember', 'Test', 'Member', 'testmember@test.local', TRUE, 'greywire', NOW(),
   'PLACEHOLDER_HASH_MEMBER', 'testsalt_member_0000000000');

-- Assign users to groups
INSERT INTO user_groups (user_id, group_id)
SELECT u.id, g.id FROM users u, `groups` g
WHERE u.handle = 'testadmin' AND g.name = 'Administrator';

INSERT INTO user_groups (user_id, group_id)
SELECT u.id, g.id FROM users u, `groups` g
WHERE u.handle = 'testuser' AND g.name = 'Standard';

INSERT INTO user_groups (user_id, group_id)
SELECT u.id, g.id FROM users u, `groups` g
WHERE u.handle = 'testunverified' AND g.name = 'Restricted';

INSERT INTO user_groups (user_id, group_id)
SELECT u.id, g.id FROM users u, `groups` g
WHERE u.handle = 'testmember' AND g.name = 'Standard';

-- Greywire pedals (Breakroom migration 090), unclaimed, for testing the claim
-- flow in the Greywire apps and on the Greywire site. Claiming one makes the
-- user a Greywire member; setup.ts resets them.
INSERT INTO greywire_pedals (model, serial, notes) VALUES
  ('Flashover', '00000000000000A1', 'Test pedal'),
  ('Flashover', '00000000000000A2', 'Test pedal');

-- testmember's pedal, claimed, with a build date (My Pedals shows "Oct 2026")
INSERT INTO greywire_pedals (model, serial, build_date, notes, claimed_by, claimed_at)
SELECT 'Flashover', '00000000000000B1', '2026-10-01', 'Test pedal (testmember)', id, NOW()
FROM users WHERE handle = 'testmember';

INSERT INTO greywire_pedal_events (pedal_id, event, to_user_id, by_user_id)
SELECT p.id, 'claimed', p.claimed_by, p.claimed_by
FROM greywire_pedals p WHERE p.serial = '00000000000000B1';

-- testmember is in the Greywire default rooms (the backend also adds them on
-- their first Greywire request)
INSERT INTO users_rooms (user_id, room_id, accepted)
SELECT u.id, cr.id, true
FROM users u, chat_rooms cr
WHERE u.handle = 'testmember' AND cr.site = 'greywire' AND cr.is_default = true;

-- Add test users to the General chat room (required for badge counts to work)
INSERT INTO users_rooms (user_id, room_id, accepted)
SELECT u.id, cr.id, true
FROM users u, chat_rooms cr
WHERE u.handle IN ('testadmin', 'testuser')
AND cr.name = 'General' AND cr.site = 'prosaurus';

-- Create default breakroom blocks for test users
INSERT INTO breakroom_blocks (user_id, block_type, content_id, x, y, w, h, title)
SELECT u.id, 'chat', (SELECT id FROM chat_rooms WHERE name = 'General' AND site = 'prosaurus'), 0, 0, 2, 2, NULL
FROM users u WHERE u.handle IN ('testadmin', 'testuser');

INSERT INTO breakroom_blocks (user_id, block_type, content_id, x, y, w, h, title)
SELECT u.id, 'blog', NULL, 2, 0, 2, 2, NULL
FROM users u WHERE u.handle IN ('testadmin', 'testuser');

INSERT INTO breakroom_blocks (user_id, block_type, content_id, x, y, w, h, title)
SELECT u.id, 'weather', NULL, 4, 0, 1, 2, NULL
FROM users u WHERE u.handle IN ('testadmin', 'testuser');

-- Create user blog settings for test users
INSERT INTO user_blog (user_id, blog_url, blog_name)
SELECT id, handle, CONCAT(handle, '''s Blog') FROM users WHERE handle IN ('testadmin', 'testuser');

-- Set bio for test users (bio column is on users table)
UPDATE users SET bio = 'Test user for automated testing' WHERE handle IN ('testadmin', 'testuser', 'testunverified', 'testmember');

-- Shortcuts for test users (enables drawer navigation to Sessions/Collections in Android tests)
INSERT INTO user_shortcuts (user_id, name, url, sort_order)
SELECT u.id, 'Sessions', '/sessions', 1 FROM users u WHERE u.handle IN ('testadmin', 'testuser');

INSERT INTO user_shortcuts (user_id, name, url, sort_order)
SELECT u.id, 'Collections', '/collections', 2 FROM users u WHERE u.handle IN ('testadmin', 'testuser');

-- ======================
-- EULA System Data
-- ======================

-- Event type for EULA acceptance requirement
INSERT INTO event_types (type, description) VALUES
  ('eula_required', 'User must accept the EULA before using the service');

-- Notification type linked to the EULA event
INSERT INTO notification_types (name, description, display_type, event_id, repeat_rule, is_active)
SELECT 'EULA Acceptance Required', 'Please accept the End User License Agreement to continue.', 'popup', id, 'once', 1
FROM event_types WHERE type = 'eula_required';

-- Pre-accept EULA for test users so they are not blocked by the EULA screen during tests
INSERT INTO notifications (notif_id, user_id, status)
SELECT nt.id, u.id, 'dismissed'
FROM notification_types nt
JOIN event_types et ON nt.event_id = et.id
JOIN users u ON u.handle IN ('testadmin', 'testuser', 'testmember')
WHERE et.type = 'eula_required';

-- ======================
-- Games / Haulonaut Test Data
-- ======================
-- A minimal, deterministic 2-sector universe so e2e tests don't depend on
-- the 1000-sector random generator. Both sectors carry the same trading
-- outpost so the outpost flow is reachable regardless of which sector a
-- freshly-created character spawns into (spawn sector is chosen at random
-- by the app, same as production).

INSERT INTO features (feature_key, name, description, is_active) VALUES
  ('games', 'Games', 'Access to the Games section', 1);

INSERT INTO feature_users (feature_id, user_id, added_method)
SELECT f.id, u.id, 'manual'
FROM features f, users u
WHERE f.feature_key = 'games' AND u.handle IN ('testadmin', 'testuser');

INSERT INTO games (game_key, name, description, is_active) VALUES
  ('haulonaut', 'Haulonaut', 'A text-based space trading and exploration game in the Trade Wars / BBS door-game tradition. Haul cargo, chart a universe of sectors, and make (or lose) your fortune.', 1);

INSERT INTO haulonaut_items (item_key, name, category, description, base_price) VALUES
  ('rations', 'Rations', 'consumable', 'Feeds your crew. Every warp burns a little.', 4),
  ('fuel', 'Fuel Cell', 'consumable', 'Extra reserve fuel.', 6),
  ('hull_plating', 'Hull Plating', 'equipment', 'Reinforces your ship''s hull.', 180),
  ('shield_generator', 'Shield Generator', 'equipment', 'Basic deflector shielding.', 400),
  ('laser_cannon', 'Laser Cannon', 'weapon', 'A modest offensive weapon.', 250);

INSERT INTO game_instances (game_id, name, status, started_at)
SELECT id, 'Test Universe', 'active', NOW() FROM games WHERE game_key = 'haulonaut';

INSERT INTO haulonaut_sectors (game_instance_id, sector_number, description)
SELECT gi.id, n.sector_number, n.description
FROM game_instances gi
JOIN games g ON g.id = gi.game_id
CROSS JOIN (
  SELECT 1 AS sector_number, 'A quiet test sector. Nothing much happens here.' AS description
  UNION ALL
  SELECT 2, 'Another quiet test sector, much like the first.'
) n
WHERE g.game_key = 'haulonaut' AND gi.name = 'Test Universe';

INSERT INTO haulonaut_sector_links (game_instance_id, from_sector_id, to_sector_id)
SELECT s1.game_instance_id, s1.id, s2.id
FROM haulonaut_sectors s1
JOIN haulonaut_sectors s2 ON s2.game_instance_id = s1.game_instance_id
JOIN game_instances gi ON gi.id = s1.game_instance_id
JOIN games g ON g.id = gi.game_id
WHERE g.game_key = 'haulonaut' AND gi.name = 'Test Universe'
  AND s1.sector_number = 1 AND s2.sector_number = 2;

INSERT INTO haulonaut_sector_links (game_instance_id, from_sector_id, to_sector_id)
SELECT s1.game_instance_id, s1.id, s2.id
FROM haulonaut_sectors s1
JOIN haulonaut_sectors s2 ON s2.game_instance_id = s1.game_instance_id
JOIN game_instances gi ON gi.id = s1.game_instance_id
JOIN games g ON g.id = gi.game_id
WHERE g.game_key = 'haulonaut' AND gi.name = 'Test Universe'
  AND s1.sector_number = 2 AND s2.sector_number = 1;

INSERT INTO haulonaut_sector_features (sector_id, feature_type, name, description)
SELECT hs.id, 'trading_outpost', 'Test Outpost', 'A small trading post for automated testing.'
FROM haulonaut_sectors hs
JOIN game_instances gi ON gi.id = hs.game_instance_id
JOIN games g ON g.id = gi.game_id
WHERE g.game_key = 'haulonaut' AND gi.name = 'Test Universe';
