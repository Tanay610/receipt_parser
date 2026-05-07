export interface LLMService {
  call(prompt: string, imageDataUrl: string): Promise<string>;
}