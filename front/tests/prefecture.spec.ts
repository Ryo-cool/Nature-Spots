import { mount, flushPromises } from "@vue/test-utils";
import { describe, expect, test, vi, beforeEach } from "vitest";
import PrefecturePage from "../pages/prefecture/[id].vue";

const mockApiGet = vi.fn();

vi.mock("~/composables/useApi", () => ({
  useApi: () => ({
    get: mockApiGet,
  }),
}));

vi.mock("~/composables/useAuth", () => ({
  useAuth: () => ({
    loggedIn: { value: false },
  }),
}));

vi.mock("vue-router", () => ({
  useRoute: () => ({
    params: { id: "13" },
  }),
}));

vi.mock("#imports", () => ({
  setPageLayout: vi.fn(),
}));

const globalStubs = {
  breadcrumbs: { template: "<nav />" },
  "v-container": { template: "<div><slot /></div>" },
  "v-progress-circular": { template: "<div class='loading' />" },
  "spot-card-grid": {
    props: ["spots"],
    template:
      "<div class='spot-card-grid'>{{ spots.map((spot) => spot.name).join(',') }}</div>",
  },
};

describe("pages/prefecture/[id].vue", () => {
  beforeEach(() => {
    mockApiGet.mockReset();
  });

  test("renders prefecture name and spots", async () => {
    mockApiGet.mockResolvedValue({
      data: {
        prefecture: { attributes: { id: 13, name: "東京都" } },
        spot: [{ id: 10, name: "高尾山", photo: { url: "/takao.jpg" } }],
      },
    });

    const wrapper = mount(PrefecturePage, {
      global: {
        stubs: globalStubs,
        mocks: {
          $t: (key: string, params?: { name?: string }) =>
            params?.name ? `${key}:${params.name}` : key,
        },
      },
    });

    await flushPromises();

    expect(mockApiGet).toHaveBeenCalledWith("/api/v1/prefectures/13");
    expect(wrapper.text()).toContain("東京都");
    expect(wrapper.text()).toContain("高尾山");
  });
});
