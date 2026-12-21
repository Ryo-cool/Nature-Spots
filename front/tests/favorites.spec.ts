import { mount, flushPromises } from "@vue/test-utils";
import { describe, expect, test, vi, beforeEach } from "vitest";
import FavoritesPage from "../pages/favorites.vue";

const mockApiGet = vi.fn();

vi.mock("~/composables/useApi", () => ({
  useApi: () => ({
    get: mockApiGet,
  }),
}));

const globalStubs = {
  "v-container": { template: "<div><slot /></div>" },
  "v-progress-circular": { template: "<div class='loading' />" },
  "spot-card-grid": {
    props: ["spots"],
    template:
      "<div class='spot-card-grid'>{{ spots.map((spot) => spot.name).join(',') }}</div>",
  },
};

describe("pages/favorites.vue", () => {
  beforeEach(() => {
    mockApiGet.mockReset();
  });

  test("loads favorite spots from user_data", async () => {
    mockApiGet.mockResolvedValue({
      data: {
        favorites: [
          { id: 1, name: "高尾山", photo: { url: "/takao.jpg" } },
          { id: 2, name: "湘南の海", photo: { url: "/shonan.jpg" } },
        ],
      },
    });

    const wrapper = mount(FavoritesPage, {
      global: {
        stubs: globalStubs,
        mocks: { $t: (key: string) => key },
      },
    });

    await flushPromises();

    expect(mockApiGet).toHaveBeenCalledWith("/api/v1/users/user_data");
    expect(wrapper.text()).toContain("高尾山,湘南の海");
  });
});
