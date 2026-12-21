<template>
  <p>{{ $t("account.password_placeholder") }}</p>
</template>

<script setup lang="ts">
definePageMeta({
  layout: "logged-in",
  middleware: "auth",
});
</script>
