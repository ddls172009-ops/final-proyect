/*
# Fix profiles table auth policies

## Problem
The `profiles` table was missing INSERT and DELETE policies.
When a user registered, `supabase.auth.signUp()` created the auth user,
but the subsequent `INSERT INTO profiles` failed silently because there
was no INSERT policy allowing the authenticated user to create their own
profile row. This made registration appear to fail.

## Changes
1. Add INSERT policy on `profiles` — allow authenticated users to insert
   their own profile row (auth.uid() = id).
2. Add DELETE policy on `profiles` — allow authenticated users to delete
   their own profile row.
3. Tighten the existing SELECT policy from `public` to `authenticated`
   so only logged-in users can view profiles.
4. Tighten the existing UPDATE policy from `public` to `authenticated`
   and add the WITH CHECK clause for safety.

## Security
- All policies scoped to `authenticated` role only.
- Ownership check `auth.uid() = id` on INSERT, UPDATE, DELETE.
- SELECT still allowed for all authenticated users (profiles are visible
  to logged-in users, which is appropriate for this app).
*/

-- Drop old loose policies
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;

-- SELECT: any authenticated user can view profiles
CREATE POLICY "profiles_select_authenticated"
    ON profiles FOR SELECT
    TO authenticated
    USING (true);

-- INSERT: authenticated users can create their own profile
CREATE POLICY "profiles_insert_own"
    ON profiles FOR INSERT
    TO authenticated
    WITH CHECK (auth.uid() = id);

-- UPDATE: authenticated users can update their own profile
CREATE POLICY "profiles_update_own"
    ON profiles FOR UPDATE
    TO authenticated
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- DELETE: authenticated users can delete their own profile
CREATE POLICY "profiles_delete_own"
    ON profiles FOR DELETE
    TO authenticated
    USING (auth.uid() = id);
