
export type Component = {
    alias: string,
    componentData: {
        propertys: {},
        className: string, 
        renderPriority: number
    },

    object: GuiObject
}

export type  CreateComponentSelector = "Frame"
	| "TextLabel"
	| "TextButton"
	| "TextBox"
	| "ImageLabel"
	| "ImageButton"
	| "ScrollingFrame"
	| "ViewportFrame"
	| "VideoFrame"
	| "CanvasGroup"

export type Unsubscribe = () -> ()
export type Subscriber<T> = (value: T, previous: T?) -> ()

export type Readable<T> = {
	get: (self: Readable<T>) -> T,
	subscribe: (self: Readable<T>, fn: Subscriber<T>, fireImmediately: boolean?) -> Unsubscribe,
}

export type Writable<T> = Readable<T> & {
	set: (self: Writable<T>, value: T) -> (),
	update: (self: Writable<T>, fn: (current: T) -> T) -> (),
}

export type Readonly<T> = Readable<T>
export type Derived<S, T> = Readable<T> & {
	source: Readable<S>,
}

export type OnChange<T> = (newValue: T, oldValue: T?) -> ()

export type Value<T> = {
	acceptOnlySameType: boolean,
	readonly: boolean,

	_onCleanup: (() -> ())?,

	useProperty: (self: Value<T>, from: Instance, name: string) -> Value<T>,
	useEasing: (self: Value<T>, easingData:  {mode: EasingMode, dumping: number, duration: number}?)->Value<T>,
	onChange: (self: Value<T>, fn: OnChange<T>, fireImmediately: boolean?) -> Unsubscribe,
	
	set: (self: Value<T>, newValue: T) -> (),
	get: (self: Value<T>) -> T,

	clean: (self: Value<T>) -> (),
}

export type Reactive<T> = T | Value<T>

export type GuiObjectProps = {
	Position: Reactive<UDim2>?,
	Size: Reactive<UDim2>?,
	AnchorPoint: Reactive<Vector2>?,
	Rotation: Reactive<number>?,
	LayoutOrder: Reactive<number>?,
	ZIndex: Reactive<number>?,

	AutomaticSize: Reactive<Enum.AutomaticSize>?,
	SizeConstraint: Reactive<Enum.SizeConstraint>?,

	Visible: Reactive<boolean>?,
	BackgroundColor3: Reactive<Color3>?,
	BackgroundTransparency: Reactive<number>?,
	BorderColor3: Reactive<Color3>?,
	BorderSizePixel: Reactive<number>?,
	BorderMode: Reactive<Enum.BorderMode>?,
	ClipsDescendants: Reactive<boolean>?,

	Active: Reactive<boolean>?,
	Selectable: Reactive<boolean>?,
	SelectionImageObject: Reactive<GuiObject?>?,
} 

export type EasingMode =
	"linear"
	| "inQuad" | "outQuad" | "inOutQuad"
	| "inCubic" | "outCubic" | "inOutCubic"
	| "inQuart" | "outQuart" | "inOutQuart"
	| "inQuint" | "outQuint" | "inOutQuint"
	| "inSine" | "outSine" | "inOutSine"
	| "inExpo" | "outExpo" | "inOutExpo"
	| "inCirc" | "outCirc" | "inOutCirc"
	| "inBack" | "outBack" | "inOutBack"
	| "inBounce" | "outBounce" | "inOutBounce"

return nil