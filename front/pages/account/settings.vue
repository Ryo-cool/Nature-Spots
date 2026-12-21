<template>
  <v-card class="mt-10">
    <v-toolbar flat color="green-lighten-4">
      <v-avatar size="120">
        <v-img :src="photo || '/default-avatar.png'" />
      </v-avatar>
      <v-toolbar-title class="ml-4">
        {{ $t("account.greeting", { name: userName }) }}
      </v-toolbar-title>
      <nuxt-link to="/account/userEdit" class="text-decoration-none">
        <v-btn class="ml-5" rounded>
          <v-icon>mdi-pencil</v-icon>
          {{ $t("account.edit_profile") }}
        </v-btn>
      </nuxt-link>
    </v-toolbar>

    <div v-if="loading" class="d-flex justify-center my-6">
      <v-progress-circular indeterminate />
    </div>
    <p v-else-if="error" class="text-error pa-4">{{ $t("account.error") }}</p>

    <template v-else>
      <v-tabs v-model="tab">
        <v-tab value="my-reviews">
          <v-icon start>mdi-account</v-icon>
          {{ $t("account.my_reviews", { count: myReviews.length }) }}
        </v-tab>
        <v-tab value="liked-reviews">
          <v-icon start>mdi-heart</v-icon>
          {{ $t("account.liked_reviews", { count: likedReviews.length }) }}
        </v-tab>
        <v-tab value="favorites">
          <v-icon start>mdi-access-point</v-icon>
          {{ $t("account.favorite_spots", { count: favoriteSpots.length }) }}
        </v-tab>
        <v-tab value="followings">
          <v-icon start>mdi-account-multiple</v-icon>
          {{ $t("account.followings", { count: followings.length }) }}
        </v-tab>
        <v-tab value="followers">
          <v-icon start>mdi-account-multiple</v-icon>
          {{ $t("account.followers", { count: followers.length }) }}
        </v-tab>
      </v-tabs>

      <v-window v-model="tab">
        <v-window-item value="my-reviews">
          <v-row class="mx-2">
            <v-col
              v-for="review in myReviews"
              :key="review.id"
              cols="12"
              md="4"
              sm="6"
            >
              <v-card>
                <v-img
                  :src="review.image?.url || '/no-image.png'"
                  :aspect-ratio="12 / 9"
                />
                <nuxt-link
                  v-if="review.spot"
                  :to="`/spots/${review.spot.id}`"
                  class="text-decoration-none"
                >
                  <v-card-title class="pb-0">{{
                    review.spot.name
                  }}</v-card-title>
                </nuxt-link>
                <v-card-text class="pb-1">
                  <v-rating :model-value="review.rating" readonly />
                </v-card-text>
                <v-card-title class="py-1">{{ review.title }}</v-card-title>
                <v-card-text>{{ review.text }}</v-card-text>
              </v-card>
            </v-col>
          </v-row>
        </v-window-item>

        <v-window-item value="liked-reviews">
          <v-row>
            <v-col
              v-for="review in likedReviews"
              :key="review.id"
              cols="12"
              md="4"
              sm="6"
            >
              <v-card>
                <v-card-text v-if="review.user">
                  <nuxt-link
                    :to="`/user/${review.user.id}`"
                    class="text-decoration-none"
                  >
                    {{ $t("account.posted_by", { name: review.user.name }) }}
                  </nuxt-link>
                </v-card-text>
                <v-img
                  :src="review.image?.url || '/no-image.png'"
                  :aspect-ratio="12 / 9"
                />
                <nuxt-link
                  v-if="review.spot"
                  :to="`/spots/${review.spot.id}`"
                  class="text-decoration-none"
                >
                  <v-card-title class="pb-0">{{
                    review.spot.name
                  }}</v-card-title>
                </nuxt-link>
                <v-card-title>{{ review.title }}</v-card-title>
                <v-card-text>{{ review.text }}</v-card-text>
              </v-card>
            </v-col>
          </v-row>
        </v-window-item>

        <v-window-item value="favorites">
          <v-card flat>
            <v-card-text v-for="spot in favoriteSpots" :key="spot.id">
              <v-img
                :src="spot.photo?.url || '/no-image.png'"
                :aspect-ratio="16 / 9"
                max-height="200"
                max-width="250"
              />
              <nuxt-link :to="`/spots/${spot.id}`" class="text-decoration-none">
                <v-card-title>{{ spot.name }}</v-card-title>
              </nuxt-link>
            </v-card-text>
          </v-card>
        </v-window-item>

        <v-window-item value="followings">
          <v-card flat>
            <v-card-text v-for="followed in followings" :key="followed.id">
              <v-avatar size="100">
                <v-img :src="followed.image?.url || '/default-avatar.png'" />
              </v-avatar>
              <nuxt-link
                :to="`/user/${followed.id}`"
                class="text-decoration-none"
              >
                <v-card-title>{{ followed.name }}</v-card-title>
              </nuxt-link>
              <follow-btn :user-id="followed.id" :initial-is-following="true" />
            </v-card-text>
          </v-card>
        </v-window-item>

        <v-window-item value="followers">
          <v-card flat>
            <v-card-text v-for="follower in followers" :key="follower.id">
              <v-avatar size="100">
                <v-img :src="follower.image?.url || '/default-avatar.png'" />
              </v-avatar>
              <nuxt-link
                :to="`/user/${follower.id}`"
                class="text-decoration-none"
              >
                <v-card-title>{{ follower.name }}</v-card-title>
              </nuxt-link>
              <follow-btn
                :user-id="follower.id"
                :initial-is-following="isFollowingUser(follower.id)"
              />
            </v-card-text>
          </v-card>
        </v-window-item>
      </v-window>
    </template>
  </v-card>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { useApi } from "~/composables/useApi";
import { useAuthStore } from "~/stores/auth";
import type { SpotResponse } from "~/types/api/spot";

definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});

interface AccountUser {
  id: number;
  name: string;
  image?: { url: string | null };
}

interface AccountReview {
  id: number;
  title: string;
  text: string;
  rating: number;
  image?: { url: string | null };
  spot?: { id: number; name: string };
  user?: AccountUser;
}

interface UserDataResponse {
  user?: AccountUser;
  reviews?: AccountReview[];
  liked_reviews?: AccountReview[];
  favorites?: SpotResponse[];
  followings?: AccountUser[];
  followers?: AccountUser[];
}

const $api = useApi();
const authStore = useAuthStore();

const tab = ref("my-reviews");
const loading = ref(true);
const error = ref(false);
const userName = ref(authStore.user?.name || "");
const photo = ref(authStore.user?.image?.url || "");
const myReviews = ref<AccountReview[]>([]);
const likedReviews = ref<AccountReview[]>([]);
const favoriteSpots = ref<SpotResponse[]>([]);
const followings = ref<AccountUser[]>([]);
const followers = ref<AccountUser[]>([]);

const isFollowingUser = (userId: number) =>
  followings.value.some((followed) => followed.id === userId);

onMounted(async () => {
  try {
    const res = await $api.get<UserDataResponse>("/api/v1/users/user_data");
    userName.value = res.data.user?.name || userName.value;
    photo.value = res.data.user?.image?.url || photo.value;
    myReviews.value = res.data.reviews || [];
    likedReviews.value = res.data.liked_reviews || [];
    favoriteSpots.value = res.data.favorites || [];
    followings.value = res.data.followings || [];
    followers.value = res.data.followers || [];
  } catch (e) {
    console.error(e);
    error.value = true;
  } finally {
    loading.value = false;
  }
});
</script>
