// Spot API 契約型定義
// 正本: back/app/serializers/spot_serializer.rb, back/app/controllers/api/v1/spots_controller.rb, docs/specs/spot-api-contract.md

export interface UploaderResource {
  url: string | null;
}

export interface ActiveHashResource {
  id: number;
  type: string;
  attributes: {
    name: string;
  };
}

export interface ActiveHashItem {
  id: number;
  name: string;
}

export interface ActiveHashJson {
  attributes: {
    id: number;
    name: string;
  };
}

export interface PrefectureShowResponse {
  prefecture: ActiveHashJson;
  spot: SpotResponse[];
}

export interface LocationShowResponse {
  location: ActiveHashJson;
  spot: SpotResponse[];
  prefecture: ActiveHashJson[];
}

export interface SpotSeasonResource {
  id: number;
  key: "spring" | "summer" | "autumn" | "winter";
  name_ja: string;
}

export interface SpotUserSummary {
  id: number;
  name: string;
  email: string;
  image: UploaderResource;
  introduction: string | null;
  created_at: string;
}

export interface SpotReviewLikeResource {
  id: number;
  user_id: number;
  created_at: string;
  updated_at: string;
}

export interface SpotReviewResource {
  id: number;
  title: string;
  text: string;
  rating: number;
  wentday: string | null;
  image: UploaderResource;
  created_at: string;
  updated_at: string;
  user: SpotUserSummary;
  likes: SpotReviewLikeResource[];
}

export interface SpotPaginationMeta {
  current_page: number;
  total_pages: number;
  total_count: number;
  per_page: number;
}

// リクエスト型 (POST /api/v1/spots, PATCH/PUT /api/v1/spots/:id)
export interface CreateSpotRequest {
  name: string;
  address: string;
  prefecture_id: number;
  location_id: number;
  photo: File;
  introduction?: string;
  latitude?: number;
  longitude?: number;
  season_ids?: number[];
}

export interface UpdateSpotRequest {
  name?: string;
  address?: string;
  prefecture_id?: number;
  location_id?: number;
  photo?: File;
  introduction?: string;
  latitude?: number;
  longitude?: number;
  season_ids?: number[];
}

// レスポンス型 (SpotSerializer#as_json)
export interface SpotResponse {
  id: number;
  name: string;
  introduction: string | null;
  photo: UploaderResource;
  address: string;
  longitude: number | null;
  latitude: number | null;
  prefecture: string | null;
  prefecture_id: number;
  location: string | null;
  location_id: number;
  seasons: SpotSeasonResource[];
  created_at: string;
  updated_at: string;
}

// SpotSerializer#with_details
export interface SpotDetailResponse extends SpotResponse {
  user: SpotUserSummary | null;
  reviews: SpotReviewResource[];
  favorite_users: SpotUserSummary[];
  favorite_user_ids: number[];
  review_count: number;
  reviews_count: number;
  average_rating: number;
  prefecture_resource: ActiveHashResource | null;
  location_resource: ActiveHashResource | null;
}

// SpotSerializer#with_ranking_data
export interface SpotRankingItem extends SpotResponse {
  review_count: number;
  average_rating: number;
}

// GET /api/v1/spots
export interface SpotsListResponse {
  spots: SpotResponse[];
  prefectures: ActiveHashItem[];
  locations: ActiveHashItem[];
  pagination: SpotPaginationMeta;
  status: string;
}

// GET /api/v1/spots/:id
export interface SpotShowResponse {
  spot: SpotDetailResponse;
  review: SpotReviewResource[];
  reviews_count: number;
  average_rating: number;
  prefecture: ActiveHashResource | null;
  location: ActiveHashResource | null;
  favuser: number | null;
  status: string;
}

// GET /api/v1/spots/seasonal
export interface SeasonalSpotsResponse {
  spots: SpotResponse[];
  season: SpotSeasonResource;
  status: string;
}

// GET /api/v1/spots/ranking
export interface SpotRankingResponse {
  spots: SpotRankingItem[];
  status: string;
}

// POST / PATCH /api/v1/spots
export interface SpotMutationResponse {
  spot: SpotResponse;
  status: string;
}
