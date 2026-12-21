<template>
  <v-container>
    <h1 class="text-h5 mb-4">{{ $t("favorite.title") }}</h1>
    <div v-if="loading" class="d-flex justify-center my-6">
      <v-progress-circular indeterminate />
    </div>
    <p v-else-if="error" class="text-error">{{ $t("favorite.error") }}</p>
    <p v-else-if="spots.length === 0">{{ $t("favorite.empty") }}</p>
    <spot-card-grid v-else :spots="spots" />
  </v-container>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { useApi } from "~/composables/useApi";
import type { SpotResponse } from "~/types/api/spot";

definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});

interface UserDataResponse {
  favorites?: SpotResponse[];
}

const $api = useApi();
const spots = ref<SpotResponse[]>([]);
const loading = ref(true);
const error = ref(false);

onMounted(async () => {
  try {
    const res = await $api.get<UserDataResponse>("/api/v1/users/user_data");
    spots.value = res.data.favorites || [];
  } catch (e) {
    console.error(e);
    error.value = true;
  } finally {
    loading.value = false;
  }
});
</script>
