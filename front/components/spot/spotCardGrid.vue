<template>
  <v-row>
    <v-col v-for="spot in spots" :key="spot.id" cols="12" sm="4">
      <v-card :to="`/spots/${spot.id}`">
        <v-img
          :src="spot.photo?.url || '/no-image.png'"
          :aspect-ratio="aspectRatio"
          cover
        />
        <v-card-title>{{ spot.name }}</v-card-title>
        <v-card-text v-if="spot.introduction">
          {{ spot.introduction }}
        </v-card-text>
      </v-card>
    </v-col>
  </v-row>
</template>

<script setup lang="ts">
import type { SpotResponse } from "~/types/api/spot";

withDefaults(
  defineProps<{
    spots: SpotResponse[];
    aspectRatio?: number;
  }>(),
  {
    aspectRatio: 12 / 9,
  },
);
</script>
