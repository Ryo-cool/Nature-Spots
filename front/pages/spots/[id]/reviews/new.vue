<template>
  <v-container class="my-7">
    <v-row justify="center">
      <v-col cols="11" md="7" sm="8">
        <h1 class="text-center">{{ $t("review.form.title") }}</h1>
        <h2>{{ $t("review.form.rating") }}</h2>
        <v-divider class="mb-2" />
        <v-rating
          v-model="rating"
          bg-color="purple-lighten-3"
          color="purple"
          hover
        />
        <h2>{{ $t("review.form.review") }}</h2>
        <v-divider class="mb-4" />
        <h4>{{ $t("review.form.review_title") }}</h4>
        <v-text-field
          v-model="title"
          :placeholder="$t('review.form.review_title_placeholder')"
          variant="outlined"
        />
        <h4>{{ $t("review.form.text") }}</h4>
        <v-textarea v-model="text" variant="outlined" />
        <h2>{{ $t("review.form.photo") }}</h2>
        <v-divider class="mb-4" />
        <v-img v-if="preview" :src="preview" max-width="300" />
        <v-file-input
          accept="image/png, image/jpeg, image/gif"
          show-size
          :label="$t('review.form.photo')"
          @update:model-value="setImage"
        />
        <h2>{{ $t("review.form.wentday") }}</h2>
        <v-divider class="mb-4" />
        <v-text-field v-model="wentday" type="month" variant="outlined" />
        <v-divider class="mb-2" />
        <v-row justify="center">
          <v-btn
            color="primary"
            min-width="300"
            :disabled="!canSubmit"
            :loading="loading"
            @click="createReview"
          >
            {{ $t("review.form.submit") }}
          </v-btn>
        </v-row>
      </v-col>
    </v-row>
  </v-container>
</template>

<script setup lang="ts">
import { computed, ref } from "vue";
import { useRoute, useRouter } from "vue-router";
import { useI18n } from "vue-i18n";
import { useApi } from "~/composables/useApi";
import { useToastStore } from "~/stores/toast";

definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});

const route = useRoute();
const router = useRouter();
const $api = useApi();
const toastStore = useToastStore();
const { t } = useI18n();

const rating = ref(0);
const title = ref("");
const text = ref("");
const wentday = ref("");
const image = ref<File | null>(null);
const preview = ref("");
const loading = ref(false);

const canSubmit = computed(
  () =>
    !!title.value.trim() &&
    !!text.value.trim() &&
    !!wentday.value &&
    rating.value >= 1,
);

const setImage = (value: File | File[] | null) => {
  const file = Array.isArray(value) ? value[0] : value;
  image.value = file ?? null;
  preview.value = file ? URL.createObjectURL(file) : "";
};

const createReview = async () => {
  if (!canSubmit.value || loading.value) return;

  loading.value = true;
  const formData = new FormData();
  formData.append("title", title.value);
  formData.append("text", text.value);
  formData.append("rating", String(rating.value));
  formData.append("wentday", wentday.value);
  if (image.value) {
    formData.append("image", image.value);
  }

  try {
    await $api.post(`/api/v1/spots/${route.params.id}/reviews`, formData);
    toastStore.showToast({
      message: t("review.form.success"),
      color: "success",
    });
    await router.push(`/spots/${route.params.id}`);
  } catch (error) {
    console.error(error);
    toastStore.showToast({
      message: t("review.form.error"),
      color: "error",
    });
  } finally {
    loading.value = false;
  }
};
</script>

<style>
h2 {
  margin: 15px 0 3px 0;
}
</style>
