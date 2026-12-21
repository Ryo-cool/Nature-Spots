<template>
  <v-container>
    <v-row justify="center">
      <v-col cols="12" sm="6" class="my-6">
        <h1 class="mb-4 text-center">{{ $t("spot.form.title") }}</h1>
        <p v-if="alert" class="text-error text-center">{{ alert }}</p>
        <v-text-field
          v-model="name"
          :label="$t('spot.form.name')"
          variant="outlined"
          @change="geocodeName"
        />
        <v-text-field
          v-model="introduction"
          :label="$t('spot.form.introduction')"
          variant="outlined"
        />
        <v-img v-if="preview" :src="preview" max-width="300" class="mb-4" />
        <v-file-input
          :label="$t('spot.form.photo')"
          accept="image/png, image/jpeg, image/gif"
          prepend-icon="mdi-camera"
          variant="outlined"
          @update:model-value="setImage"
        />
        <v-select
          v-model="prefectureId"
          :label="$t('spot.form.prefecture')"
          item-title="attributes.name"
          item-value="attributes.id"
          :items="prefectures"
          variant="outlined"
        />
        <v-text-field
          v-model="address"
          :label="$t('spot.form.address')"
          variant="outlined"
        />
        <v-select
          v-model="locationId"
          :label="$t('spot.form.location')"
          item-title="attributes.name"
          item-value="attributes.id"
          :items="locations"
          variant="outlined"
        />
        <v-btn
          color="primary"
          block
          :loading="submitting"
          :disabled="!canSubmit"
          @click="createSpot"
        >
          {{ $t("spot.form.submit") }}
        </v-btn>
      </v-col>
    </v-row>
  </v-container>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from "vue";
import { useRouter } from "vue-router";
import { useI18n } from "vue-i18n";
import { useApi } from "~/composables/useApi";
import { useToastStore } from "~/stores/toast";
import type { ActiveHashJson } from "~/types/api/spot";

definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});

interface GoogleGeocoderResult {
  formatted_address: string;
  geometry: {
    location: {
      lat: () => number;
      lng: () => number;
    };
  };
}

interface GoogleMapsApi {
  Geocoder: new () => {
    geocode: (
      request: { address: string },
      callback: (
        results: GoogleGeocoderResult[] | null,
        status: string,
      ) => void,
    ) => void;
  };
}

const $api = useApi();
const router = useRouter();
const toastStore = useToastStore();
const { t } = useI18n();
const config = useRuntimeConfig();

const name = ref("");
const introduction = ref("");
const prefectureId = ref<number | null>(null);
const locationId = ref<number | null>(null);
const address = ref("");
const lat = ref<number | null>(null);
const lng = ref<number | null>(null);
const alert = ref("");
const image = ref<File | null>(null);
const preview = ref("");
const prefectures = ref<ActiveHashJson[]>([]);
const locations = ref<ActiveHashJson[]>([]);
const submitting = ref(false);
const geocoder = ref<InstanceType<GoogleMapsApi["Geocoder"]> | null>(null);

const canSubmit = computed(
  () =>
    name.value.trim().length >= 2 &&
    !!prefectureId.value &&
    !!locationId.value &&
    !!address.value.trim() &&
    !!image.value,
);

const loadGoogleMaps = async (): Promise<GoogleMapsApi | null> => {
  const apiKey = config.public.googleMapsApiKey;
  if (!apiKey || !import.meta.client) return null;

  const existing = (window as Window & { google?: { maps?: GoogleMapsApi } })
    .google?.maps;
  if (existing) return existing;

  await new Promise<void>((resolve, reject) => {
    const script = document.createElement("script");
    script.src = `https://maps.googleapis.com/maps/api/js?key=${apiKey}`;
    script.async = true;
    script.onload = () => resolve();
    script.onerror = () => reject(new Error("Google Maps failed to load"));
    document.head.appendChild(script);
  });

  return (
    (window as Window & { google?: { maps?: GoogleMapsApi } }).google?.maps ||
    null
  );
};

const geocodeName = () => {
  if (!geocoder.value || !name.value.trim()) return;

  geocoder.value.geocode({ address: name.value }, (results, status) => {
    if (status === "OK" && results?.[0]) {
      alert.value = "";
      lat.value = results[0].geometry.location.lat();
      lng.value = results[0].geometry.location.lng();
      address.value = results[0].formatted_address.replace("日本、", "");
    } else {
      alert.value = t("spot.form.geocode_error");
    }
  });
};

const setImage = (value: File | File[] | null) => {
  const file = Array.isArray(value) ? value[0] : value;
  image.value = file ?? null;
  preview.value = file ? URL.createObjectURL(file) : "";
};

const createSpot = async () => {
  if (!canSubmit.value || !image.value || submitting.value) return;

  submitting.value = true;
  const formData = new FormData();
  formData.append("photo", image.value);
  formData.append("name", name.value);
  formData.append("introduction", introduction.value);
  formData.append("prefecture_id", String(prefectureId.value));
  formData.append("location_id", String(locationId.value));
  formData.append("address", address.value);
  if (lat.value !== null) formData.append("latitude", String(lat.value));
  if (lng.value !== null) formData.append("longitude", String(lng.value));

  try {
    await $api.post("/api/v1/spots", formData);
    toastStore.showToast({
      message: t("spot.form.success"),
      color: "success",
    });
    await router.push("/");
  } catch (error) {
    console.error(error);
    toastStore.showToast({
      message: t("spot.form.error"),
      color: "error",
    });
  } finally {
    submitting.value = false;
  }
};

onMounted(async () => {
  try {
    const [prefectureRes, locationRes] = await Promise.all([
      $api.get<ActiveHashJson[]>("/api/v1/prefectures"),
      $api.get<ActiveHashJson[]>("/api/v1/locations"),
    ]);
    prefectures.value = prefectureRes.data || [];
    locations.value = locationRes.data || [];
  } catch (error) {
    console.error(error);
  }

  try {
    const maps = await loadGoogleMaps();
    if (maps) {
      geocoder.value = new maps.Geocoder();
    }
  } catch (error) {
    console.error(error);
  }
});
</script>
