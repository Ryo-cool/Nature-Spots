<template>
  <v-container>
    <v-form>
      <v-row>
        <v-col cols="12" md="4">
          <v-text-field
            v-model="name"
            :label="$t('account.name')"
            variant="outlined"
          />
        </v-col>
        <v-col cols="12" md="4">
          <v-text-field
            v-model="introduction"
            :label="$t('account.introduction')"
            variant="outlined"
          />
        </v-col>
      </v-row>
      <v-row>
        <v-col cols="12" md="6">
          <v-img v-if="preview" :src="preview" max-width="300" class="mb-4" />
          <v-file-input
            :label="$t('account.photo')"
            accept="image/png, image/jpeg, image/gif"
            prepend-icon="mdi-camera"
            variant="outlined"
            @update:model-value="setImage"
          />
        </v-col>
      </v-row>
      <v-row>
        <v-col cols="12" md="3">
          <v-btn color="primary" :loading="submitting" @click="saveProfile">
            {{ $t("account.save") }}
          </v-btn>
        </v-col>
      </v-row>
    </v-form>
  </v-container>
</template>

<script setup lang="ts">
import { onMounted, ref } from "vue";
import { useRouter } from "vue-router";
import { useI18n } from "vue-i18n";
import { useApi } from "~/composables/useApi";
import { useAuthStore } from "~/stores/auth";
import { useToastStore } from "~/stores/toast";

definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});

interface UserShowResponse {
  user?: {
    id: number;
    name: string;
    introduction?: string | null;
    image?: { url: string | null };
  };
}

const $api = useApi();
const router = useRouter();
const authStore = useAuthStore();
const toastStore = useToastStore();
const { t } = useI18n();

const name = ref("");
const introduction = ref("");
const image = ref<File | null>(null);
const preview = ref("");
const submitting = ref(false);

const setImage = (value: File | File[] | null) => {
  const file = Array.isArray(value) ? value[0] : value;
  image.value = file ?? null;
  preview.value = file ? URL.createObjectURL(file) : preview.value;
};

const saveProfile = async () => {
  const userId = authStore.user?.id;
  if (!userId || submitting.value) return;

  submitting.value = true;
  const formData = new FormData();
  formData.append("name", name.value);
  formData.append("introduction", introduction.value);
  if (image.value) {
    formData.append("image", image.value);
  }

  try {
    await $api.put(`/api/v1/users/${userId}`, formData);
    toastStore.showToast({
      message: t("account.save_success"),
      color: "success",
    });
    await router.push("/account/settings");
  } catch (error) {
    console.error(error);
    toastStore.showToast({
      message: t("account.save_error"),
      color: "error",
    });
  } finally {
    submitting.value = false;
  }
};

onMounted(async () => {
  const userId = authStore.user?.id;
  if (!userId) return;

  try {
    const res = await $api.get<UserShowResponse>(`/api/v1/users/${userId}`);
    name.value = res.data.user?.name || "";
    introduction.value = res.data.user?.introduction || "";
    preview.value = res.data.user?.image?.url || "";
  } catch (error) {
    console.error(error);
  }
});
</script>
