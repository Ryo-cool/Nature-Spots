<template>
  <v-container>
    <breadcrumbs />
    <h1 class="text-h5 mb-4">
      {{ $t("spot.list.title", { name: locationName }) }}
    </h1>
    <div v-if="loading" class="d-flex justify-center my-6">
      <v-progress-circular indeterminate />
    </div>
    <p v-else-if="error" class="text-error">{{ $t("spot.list.error") }}</p>
    <p v-else-if="spots.length === 0">{{ $t("spot.list.empty") }}</p>
    <spot-card-grid v-else :spots="spots" :aspect-ratio="16 / 9" />
  </v-container>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { useRoute } from "vue-router";
import { setPageLayout } from "#imports";
import { useAuth } from "~/composables/useAuth";
import { useApi } from "~/composables/useApi";
import type { LocationShowResponse, SpotResponse } from "~/types/api/spot";

definePageMeta({
  layout: "before-login",
});

const route = useRoute();
const { loggedIn } = useAuth();
const $api = useApi();

const locationName = ref("");
const spots = ref<SpotResponse[]>([]);
const loading = ref(true);
const error = ref(false);

onMounted(async () => {
  if (loggedIn.value) {
    setPageLayout("logged-in");
  }

  try {
    const res = await $api.get<LocationShowResponse>(
      `/api/v1/locations/${route.params.id}`,
    );
    locationName.value = res.data.location?.attributes?.name || "";
    spots.value = Array.isArray(res.data.spot) ? res.data.spot : [];
  } catch (e) {
    console.error(e);
    error.value = true;
  } finally {
    loading.value = false;
  }
});
</script>
