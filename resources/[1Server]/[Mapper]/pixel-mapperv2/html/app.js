import inlinesvg from './utils/inlineSvg.js';

const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : "pixel-mapperv2";

window.postNUI = async (name, data) => {
    try {
        const response = await fetch(`https://${resourceName}/${name}`, {
            method: "POST",
            mode: "cors",
            cache: "no-cache",
            credentials: "same-origin",
            headers: {
                "Content-Type": "application/json"
            },
            redirect: "follow",
            referrerPolicy: "no-referrer",
            body: data != null && data != undefined ? JSON.stringify(data) : ""
        });
        return response.ok;
    } catch (error) {
    }
};

const store = Vuex.createStore({
    state: {},
    mutations: {},
    actions: {}
});

const app = Vue.createApp({
    components: {
        inlinesvg,
        lazyimage: {
            props: ['src', 'alt'],
            template: `<img :src="src" :alt="alt" loading="lazy" />`
        }
    },

    data: () => ({
        GizmoKey: [],
        valueEditing: "",
        isEditing: "",
        displayedProps: [],
        itemsToLoad: 39,
        currentLoadIndex: 0,
        ListenClick : false,
        TypeMod: "Translate",
        TypeVisible : "World",
        ShowTextUI : false,
        ButtonHover: null,
        FavoriteHover : null,
        FavoriteModels: [],
        Show: false,
        SearchInput: '',
        IsSearching: false,
        Categories: [],
        CategoryHover: -1,
        SelectedCategory: 'all',
        Inputs: {
            invincible: false,
            freeze: false,
            database: false,
            collision: false,
            invisibility: false
        },
        Props: [],
        PropHover: -1,
        SelectedProp: -1,
        tabStyle: {
            background: '',
            clipPath: ''
        },
        bgStyle: {
            backgroundImage: "url(./img/bg.png)",
            backgroundSize: "cover",
            backgroundPosition: "center",
            backgroundRepeat: "no-repeat",
        },
        tabSearchVisibility: true,
        tabPropsVisibility: true,
        coords: {
            x: 0.0,
            y: 0.0,
            z: 0.0
        },
        rotation: {
            x: 0.0,
            y: 0.0,
            z: 0.0
        },
        Language: {},
        TextBtnChange : "",
        NameProp : ""
    }),

    methods: {
        EditValue(type) {
            this.isEditing = type;
            this.$nextTick(() => {
                this.$refs.inputField.focus();
            });
            postNUI('ChangeStateEditing');
        },

        SaveValue(typePosition, typeDimension) {
            if (this.valueEditing != "") {
                if (typePosition == "coords") {
                    this.coords[typeDimension] = this.valueEditing;
                } else {
                    this.rotation[typeDimension] = this.valueEditing;
                }
                postNUI('SetPosition', { typePosition: typePosition, typeDimension : typeDimension, value : this.valueEditing});
            }
            if (this.isEditing != "") {
                postNUI('ChangeStateEditing');
            }
            this.isEditing = "";
            this.valueEditing = "";
        },

        ValidateInput(event, typePosition, typeDimension) {
            const regex = /^-?[0-9]*\.?[0-9]*$/;
            if (!regex.test(event.target.value)) {
                if (typePosition == "coords") {
                    event.target.value = this.coords[typeDimension];
                } else {
                    event.target.value = this.rotation[typeDimension];
                }
            }
            this.valueEditing = event.target.value;
        },

        ChangePosition(event, typeChange, typePosition, typeDimension) {
            event.stopPropagation();
            postNUI('ChangePosition', { typeChange: typeChange, typePosition: typePosition, typeDimension : typeDimension});
        },

        SelectCategory(index, event) {
            event.stopPropagation();
            this.SelectedCategory = this.SelectedCategory === index ? 'all' : index;
        },

        ActiveMode(mode, event) {
            event.stopPropagation();
            this.Inputs[mode] = !this.Inputs[mode];
            postNUI('UpdateStateMode', { mode: mode, state: this.Inputs[mode] });
        },

        ClickAction(type, event) {
            event.stopPropagation();
            if (type === "change_object") {
                postNUI('ChangeObject');
                this.ClearRightTab();
            } else if (type === "delete_permanent") {
                postNUI('DeletePermanent');
                this.ClearRightTab();
            } else if (type === "delete_onetime") {
                postNUI('DeleteOneTime');
                this.ClearRightTab();
            }
        },

        AddFavorite(event, model, name, img) {
            event.stopPropagation();
            var index = this.FavoriteModels.indexOf(model);
            if (index > -1) {
                this.FavoriteModels.splice(index, 1);

                var indexProp = this.Props.findIndex(fav => fav.model === model && fav.category == "favorite");
                if (indexProp > -1) {
                    this.Props.splice(indexProp, 1);
                }
                postNUI('RemoveFavorite', {model : model});
            } else {
                this.FavoriteModels.push(model);
                this.Props.push({model : model, name : name, img : img, category : "favorite"});
                postNUI('AddFavorite', {model : model, name : name, img : img});
            }
        },

        IsFavorite(model) {
            return this.FavoriteModels.includes(model);
        },

        SelectProp(index, v, event) {
            event.stopPropagation();
            this.CloseLeftTab();

            if (this.SelectedProp !== index) {
                this.SelectedProp = index;
                postNUI('CreateSelectedProp', v.model);
            }
        },

        Searching(state) {
            this.IsSearching = state;
            postNUI('ChangeStateSearching', {state : this.IsSearching});
        },

        OpenRightTab() {
            this.CloseLeftTab();
            
            this.ClearRightTab();
        },

        ClearRightTab() {
            this.resetCoordsAndRotation();
            this.resetInputs();
            this.NameProp = "";
        },

        CloseLeftTab() {
            this.tabStyle.background = "linear-gradient(90deg, rgba(0, 6, 21, 0.95) 0%, rgba(3, 11, 34, 0.95) 100%)";
            this.tabStyle.clipPath = "polygon(30px 0, 100% 0, 100% 100%, 0 100%, 0 30px)";
            this.bgStyle.backgroundImage = "none";
            this.tabSearchVisibility = false;
            this.tabPropsVisibility = false;
        },

        OpenLeftTab() {
            this.ClearRightTab();

            this.tabStyle.background = "none";
            this.tabStyle.clipPath = "none";
            this.bgStyle.backgroundImage = "url(./img/bg.png)";
            this.tabSearchVisibility = true;
            this.tabPropsVisibility = true;

            this.SearchInput = '';
            this.IsSearching = false;
            this.PropHover = -1;
            this.SelectedProp = -1;
        },

        ClearLeftTab() {
            this.SearchInput = '';
            this.IsSearching = false;
            this.CategoryHover = -1;
            this.SelectedCategory = 'all';
            this.PropHover = -1;
            this.SelectedProp = -1;
        },

        CloseUI() {
            this.TypeMod = "Translate";
            this.TypeVisible = "World";
            this.ShowTextUI = false;
            this.Show = false;
            this.OpenLeftTab();
            this.SearchInput = '';
            this.IsSearching = false;
            this.Categories = {};
            this.CategoryHover = -1;
            this.SelectedCategory = 'all';

            this.PropHover = -1;
            this.SelectedProp = -1;

            this.displayedProps = {},
            this.itemsToLoad = 39,
            this.currentLoadIndex = 0,

            this.ListenClick = false;

            this.ClearRightTab();

            this.valueEditing = "";
            this.isEditing = "";

            postNUI('CloseUI');
        },

        resetCoordsAndRotation() {
            this.coords = { x: 0.0, y: 0.0, z: 0.0 };
            this.rotation = { x: 0.0, y: 0.0, z: 0.0 };
        },

        resetInputs() {
            this.Inputs = {
                invincible: false,
                freeze: false,
                database: false,
                collision: false,
                invisibility: false
            };
        },

        roundToTwoDecimals(number) {
            return Math.round(number * 100) / 100;
        },

        UpdateInfo(coords, rotation, name) {
            this.NameProp = name;
            this.coords = {
                x: this.roundToTwoDecimals(coords.x),
                y: this.roundToTwoDecimals(coords.y),
                z: this.roundToTwoDecimals(coords.z)
            };
            this.rotation = {
                x: this.roundToTwoDecimals(rotation.x),
                y: this.roundToTwoDecimals(rotation.y),
                z: this.roundToTwoDecimals(rotation.z)
            };
        },

        loadMoreProps() {
            const nextIndex = this.currentLoadIndex + this.itemsToLoad;
            const moreItems = this.FilterProps.slice(this.currentLoadIndex, nextIndex);
            this.displayedProps.push(...moreItems);
            this.currentLoadIndex = nextIndex;
        },
      
        handleScroll(event) {
            var bottom = false;
            if (((event.target.scrollHeight - event.target.scrollTop) - event.target.clientHeight) < 2) {
                bottom = true;
            }
            if (bottom) {
              this.loadMoreProps();
            }
        },
    },

    computed: {
        FilterProps() {
            let x = this.Props;
            if (this.SelectedCategory !== 'all') {
                x = x.filter(v => v.category === this.SelectedCategory);
            } else {
                x = x.filter(v => v.category !== "favorite");
            }
            if (this.SearchInput !== '') {
                x = x.filter(v => v.name.toLowerCase().includes(this.SearchInput.toLowerCase()) || v.model.toLowerCase().includes(this.SearchInput.toLowerCase()));
                postNUI("UpdateSearchInput", this.SearchInput);
            }
            return x;
        }
    },

    watch: {
        FilterProps() {
            this.displayedProps = [];
            this.currentLoadIndex = 0;
            this.loadMoreProps();
        }
    },

    /* beforeUnmount() {
        window.removeEventListener('keyup', this.onKeyUp);
    }, */

    mounted() {
        this.loadMoreProps();
        window.addEventListener("message", event => {
            const data = event.data;
            switch (data.action) {
                case 'OpenMenu':
                    this.Categories = data.categories;
                    this.Props = data.props;
                    this.Props.forEach((v, index) => {
                        if (v.category == "favorite") {
                            var indexProp = this.FavoriteModels.indexOf(v.model);
                            if (indexProp == -1) {
                                this.FavoriteModels.push(v.model);
                            }
                        }
                    });
                    this.Show = true;
                    break;
                case 'ClearRightTab':
                    this.ClearRightTab();
                    break;
                case 'ClearLeftTab':
                    this.ClearLeftTab();
                    break;
                case 'OpenLeftTab':
                    this.OpenLeftTab();
                    break;
                case 'CloseLeftTab':
                    this.CloseLeftTab();
                    break;
                case 'CloseUI':
                    this.CloseUI();
                    break;
                case 'UpdateInfo':
                    this.UpdateInfo(data.coords, data.rotation, data.nameProp);
                    break;
                case 'InitLanguage':
                    this.Language = data.language;
                    this.GizmoKey = data.gizmoKey;
                    if (this.GizmoKey['snap_to_ground'] == "LMENU") {
                        this.GizmoKey['snap_to_ground'] = "LALT";
                    }
                    if (this.GizmoKey['done_editing'] == "RETURN") {
                        this.GizmoKey['done_editing'] = "ENTER";
                    }
                    this.TextBtnChange = this.Language['change_object'];
                    break;
                case 'InitProps':
                    this.Show = true;
                    this.Categories = data.categories;
                    this.Props = data.props;
                    this.Props.forEach((v, index) => {
                        if (v.category == "favorite") {
                            var indexProp = this.FavoriteModels.indexOf(v.model);
                            if (indexProp == -1) {
                                this.FavoriteModels.push(v.model);
                            }
                        }
                    });
                    setTimeout(() => {
                        this.Show = false;
                    }, 500);
                    break;
                case 'SendInputsInfo':
                    this.Inputs = data.inputs
                    break;
                case 'ShowTextUI':
                    this.ShowTextUI = data.show
                    break;
                case 'UpdateTypeMode':
                    this.TypeMod = data.mode
                    break;
                case 'UpdateTypeVisible':
                    this.TypeVisible = data.mode
                    break;
                case 'StartListenClick':
                    this.ListenClick = true;
                    break;
                case 'StopListenClick':
                    this.ListenClick = false;
                    break;
                case 'ReCloseMenu':
                    if (this.Show == true) {
                        this.Show = false;
                    }
                    break;
                default:
                    break;
            }
        });

        window.addEventListener('keydown', event => {
            if (event.key === "Escape") {
                this.CloseUI();
            }
        });

        window.addEventListener('click', event => {
            if (event.button === 0) {
                if (this.ListenClick == true) {
                    postNUI("ClickObject");
                }
            }
        });
    }
});
app.use(store).mount("#app");
