<template>
  <v-container>
    <NuxtPage />
  </v-container>
</template>

<script setup lang="ts">
definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});
</script>
