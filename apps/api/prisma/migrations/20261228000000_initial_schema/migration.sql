-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "RestaurantCategory" AS ENUM ('CAFE', 'DESSERT', 'RESTAURANT');

-- CreateEnum
CREATE TYPE "GameStatus" AS ENUM ('PLAYING', 'WON', 'LOST');

-- CreateEnum
CREATE TYPE "RevealChoice" AS ENUM ('UNGATEKEPT', 'GATEKEPT');

-- CreateTable
CREATE TABLE "restaurants" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category" "RestaurantCategory" NOT NULL,
    "cuisine" TEXT NOT NULL,
    "country" TEXT NOT NULL DEFAULT 'Canada',
    "city" TEXT NOT NULL,
    "neighbourhood" TEXT,
    "rating" DECIMAL(2,1),
    "price_level" INTEGER,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "address" TEXT,
    "google_maps_url" TEXT,
    "rating_checked_at" TIMESTAMPTZ(3),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "restaurants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "restaurant_photos" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "restaurant_id" UUID NOT NULL,
    "storage_path" TEXT NOT NULL,
    "credit" TEXT,
    "approved" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "restaurant_photos_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "daily_challenges" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "restaurant_id" UUID NOT NULL,
    "photo_id" UUID NOT NULL,
    "challenge_date" DATE NOT NULL,
    "category" "RestaurantCategory" NOT NULL,
    "city" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "daily_challenges_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "game_sessions" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "challenge_id" UUID NOT NULL,
    "player_id" UUID NOT NULL,
    "status" "GameStatus" NOT NULL DEFAULT 'PLAYING',
    "reveal_choice" "RevealChoice",
    "started_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMPTZ(3),

    CONSTRAINT "game_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "guesses" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "session_id" UUID NOT NULL,
    "restaurant_id" UUID NOT NULL,
    "guess_number" INTEGER NOT NULL,
    "is_correct" BOOLEAN NOT NULL DEFAULT false,
    "feedback" JSONB NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "guesses_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "restaurants_slug_key" ON "restaurants"("slug");

-- CreateIndex
CREATE INDEX "restaurants_city_category_is_active_idx" ON "restaurants"("city", "category", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "restaurant_photos_storage_path_key" ON "restaurant_photos"("storage_path");

-- CreateIndex
CREATE INDEX "restaurant_photos_restaurant_id_idx" ON "restaurant_photos"("restaurant_id");

-- CreateIndex
CREATE UNIQUE INDEX "restaurant_photos_id_restaurant_id_key" ON "restaurant_photos"("id", "restaurant_id");

-- CreateIndex
CREATE UNIQUE INDEX "daily_challenges_restaurant_id_key" ON "daily_challenges"("restaurant_id");

-- CreateIndex
CREATE UNIQUE INDEX "daily_challenges_challenge_date_category_city_key" ON "daily_challenges"("challenge_date", "category", "city");

-- CreateIndex
CREATE INDEX "game_sessions_player_id_idx" ON "game_sessions"("player_id");

-- CreateIndex
CREATE INDEX "game_sessions_challenge_id_status_idx" ON "game_sessions"("challenge_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "game_sessions_challenge_id_player_id_key" ON "game_sessions"("challenge_id", "player_id");

-- CreateIndex
CREATE UNIQUE INDEX "guesses_session_id_guess_number_key" ON "guesses"("session_id", "guess_number");

-- CreateIndex
CREATE UNIQUE INDEX "guesses_session_id_restaurant_id_key" ON "guesses"("session_id", "restaurant_id");

-- AddForeignKey
ALTER TABLE "restaurant_photos" ADD CONSTRAINT "restaurant_photos_restaurant_id_fkey" FOREIGN KEY ("restaurant_id") REFERENCES "restaurants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "daily_challenges" ADD CONSTRAINT "daily_challenges_photo_id_restaurant_id_fkey" FOREIGN KEY ("photo_id", "restaurant_id") REFERENCES "restaurant_photos"("id", "restaurant_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "game_sessions" ADD CONSTRAINT "game_sessions_challenge_id_fkey" FOREIGN KEY ("challenge_id") REFERENCES "daily_challenges"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "guesses" ADD CONSTRAINT "guesses_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "game_sessions"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "guesses" ADD CONSTRAINT "guesses_restaurant_id_fkey" FOREIGN KEY ("restaurant_id") REFERENCES "restaurants"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


ALTER TABLE public.restaurants
ADD CONSTRAINT valid_rating
CHECK (rating BETWEEN 0 AND 5);

ALTER TABLE public.restaurants
ADD CONSTRAINT valid_price_level
CHECK (price_level BETWEEN 1 AND 4);

ALTER TABLE public.restaurants
ADD CONSTRAINT valid_latitude
CHECK (latitude BETWEEN -90 AND 90);

ALTER TABLE public.restaurants
ADD CONSTRAINT valid_longitude
CHECK (longitude BETWEEN -180 AND 180);

ALTER TABLE public.restaurants
ADD CONSTRAINT coordinates_pair
CHECK (
  (latitude IS NULL AND longitude IS NULL)
  OR
  (latitude IS NOT NULL AND longitude IS NOT NULL)
);

ALTER TABLE public.guesses
ADD CONSTRAINT valid_guess_number
CHECK (guess_number BETWEEN 1 AND 5);


ALTER TABLE public.restaurants
ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.restaurant_photos
ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.daily_challenges
ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.game_sessions
ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.guesses
ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE
  public.restaurants,
  public.restaurant_photos,
  public.daily_challenges,
  public.game_sessions,
  public.guesses
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE
  public.restaurants,
  public.restaurant_photos,
  public.daily_challenges
TO ungatekept_api;

GRANT SELECT, INSERT, UPDATE ON TABLE
  public.game_sessions,
  public.guesses
TO ungatekept_api;

CREATE POLICY backend_restaurants
ON public.restaurants
FOR SELECT TO ungatekept_api
USING (true);

CREATE POLICY backend_photos
ON public.restaurant_photos
FOR SELECT TO ungatekept_api
USING (true);

CREATE POLICY backend_challenges
ON public.daily_challenges
FOR SELECT TO ungatekept_api
USING (true);

CREATE POLICY backend_sessions
ON public.game_sessions
FOR ALL TO ungatekept_api
USING (true)
WITH CHECK (true);

CREATE POLICY backend_guesses
ON public.guesses
FOR ALL TO ungatekept_api
USING (true)
WITH CHECK (true);

