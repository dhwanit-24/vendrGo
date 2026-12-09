# VendrGo

Flutter + Supabase (`vendr_go`, ref `azcglnqpmyuzgbdpmkrb`) street-food stall finder; Customer / Vendor / Admin. College project for faculty evaluation. Background: `handoff.md`.

## Rules
- Edit files in `C:\vendr_go` itself, never in a `.claude\worktrees\...` copy.
- Don't commit until I've tested on a device and say so; I handle git.
- After changes: `flutter analyze` (2 known old issues) and `flutter test`.
- Theme tokens live in `lib/core/theme/` (Plus Jakarta Sans, orange #FF6B35). Shared widgets in `lib/shared/widgets/`.
- SQL helpers are in `supabase/` (git-ignored): seed, add photos, remove demo data, admin policies. Check the live schema before writing SQL.
- Admin = a normal account with `profiles.role = 'admin'`.

## Where we are (last updated 2026-11-30, last work session 2026-10-30)
- Last commit `73eff7b` "app running with all changes" (2026-10-30): Zomato-style revamp, info-rich admin panel, category add/rename/delete, faculty fixes (dialog crash, Supabase Storage images, radius chip). Demo data (12 customers/vendors/stalls, photos) seeded in the live DB. 23 tests pass.
- Git shows `output/VendrGo_Presentation.pptx` deleted and `CLAUDE.md` untracked.
- **Open / waiting on me:**
  - Team details for the 14-slide product deck (4 students' names, roll numbers, college, guide, year); `ppt-master` was rejected (needed pip install).
  - Optional DB fixes: reset "Kulfi Kingdom" to pending, revoke the 3 sign-up helper functions, merge duplicate RLS policies, fix the `set_updated_at` search path.
  - Small leftovers: 9 empty `lib/` folders, white-on-orange contrast 2.8:1, native launch screens, vendor analytics (not built).
- Full past conversations: `C:\Users\DHWANIT\claude-chat-history\VendrGo.md` (read only the part you need).
